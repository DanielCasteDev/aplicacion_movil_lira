import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'auth_service.dart';
import 'connectivity_service.dart';
import 'offline_sync_service.dart';

class OfflineAuthService extends ChangeNotifier {
  static final OfflineAuthService _instance = OfflineAuthService._internal();
  factory OfflineAuthService() => _instance;
  OfflineAuthService._internal();

  static const String _offlineLoginKey = 'offline_login_attempts';
  static const String _lastOnlineLoginKey = 'last_online_login';
  static const String _offlineModeKey = 'offline_mode_enabled';

  late SharedPreferences _prefs;
  bool _isInitialized = false;

  // Estado offline
  bool _isOfflineMode = false;
  List<Map<String, dynamic>> _offlineLoginAttempts = [];
  DateTime? _lastOnlineLogin;

  bool get isInitialized => _isInitialized;
  bool get isOfflineMode => _isOfflineMode;
  List<Map<String, dynamic>> get offlineLoginAttempts =>
      List.unmodifiable(_offlineLoginAttempts);
  DateTime? get lastOnlineLogin => _lastOnlineLogin;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadOfflineData();
      await _checkOfflineMode();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error inicializando OfflineAuthService: $e');
    }
  }

  // Cargar datos offline
  Future<void> _loadOfflineData() async {
    try {
      // Cargar intentos de login offline
      final offlineAttemptsString = _prefs.getString(_offlineLoginKey);
      if (offlineAttemptsString != null) {
        final List<dynamic> attempts = json.decode(offlineAttemptsString);
        _offlineLoginAttempts =
            attempts.map((item) => Map<String, dynamic>.from(item)).toList();
      }

      // Cargar timestamp de último login online
      final lastOnlineTimestamp = _prefs.getInt(_lastOnlineLoginKey);
      if (lastOnlineTimestamp != null) {
        _lastOnlineLogin = DateTime.fromMillisecondsSinceEpoch(
          lastOnlineTimestamp,
        );
      }

      // Cargar configuración de modo offline
      _isOfflineMode = _prefs.getBool(_offlineModeKey) ?? false;
    } catch (e) {
      debugPrint('Error cargando datos offline: $e');
    }
  }

  // Verificar modo offline
  Future<void> _checkOfflineMode() async {
    try {
      final connectivityService = ConnectivityService();
      final isOnline = connectivityService.isOnline;

      if (!isOnline) {
        _isOfflineMode = true;
        await _prefs.setBool(_offlineModeKey, true);
      }
    } catch (e) {
      debugPrint('Error verificando modo offline: $e');
      _isOfflineMode = true; // Por defecto, asumir offline si hay error
    }
  }

  // Verificar si se puede hacer login offline
  Future<bool> canLoginOffline() async {
    try {
      final hasStoredUser = await AuthService.getUserData() != null;
      final hasStoredToken = await AuthService.getToken() != null;

      return hasStoredUser && hasStoredToken;
    } catch (e) {
      debugPrint('Error verificando login offline: $e');
      return false;
    }
  }

  // Intentar login offline
  Future<bool> attemptOfflineLogin() async {
    try {
      if (await canLoginOffline()) {
        // Verificar si el token no ha expirado (simplificado)
        final token = await AuthService.getToken();
        if (token != null && token.isNotEmpty) {
          _isOfflineMode = true;
          await _prefs.setBool(_offlineModeKey, true);
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('Error en login offline: $e');
      return false;
    }
  }

  // Guardar intento de login offline
  Future<void> addOfflineLoginAttempt(Map<String, dynamic> userData) async {
    try {
      final attempt = {
        'userData': userData,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'synced': false,
        'type': 'login',
      };

      _offlineLoginAttempts.add(attempt);
      await _saveOfflineLoginAttempts();

      // Agregar a cola de sincronización
      final offlineSyncService = OfflineSyncService();
      await offlineSyncService.addPendingAction('login_attempt', attempt);

      notifyListeners();
    } catch (e) {
      debugPrint('Error agregando intento de login offline: $e');
    }
  }

  // Guardar intentos de login offline
  Future<void> _saveOfflineLoginAttempts() async {
    try {
      final attemptsString = json.encode(_offlineLoginAttempts);
      await _prefs.setString(_offlineLoginKey, attemptsString);
    } catch (e) {
      debugPrint('Error guardando intentos de login offline: $e');
    }
  }

  // Marcar login online exitoso
  Future<void> markOnlineLogin() async {
    try {
      _lastOnlineLogin = DateTime.now();
      await _prefs.setInt(
        _lastOnlineLoginKey,
        _lastOnlineLogin!.millisecondsSinceEpoch,
      );

      // Desactivar modo offline
      _isOfflineMode = false;
      await _prefs.setBool(_offlineModeKey, false);

      notifyListeners();
    } catch (e) {
      debugPrint('Error marcando login online: $e');
    }
  }

  // Sincronizar datos offline cuando vuelva la conexión
  Future<bool> syncOfflineData() async {
    try {
      final offlineSyncService = OfflineSyncService();
      final success = await offlineSyncService.syncPendingActions();

      if (success) {
        // Marcar intentos de login como sincronizados
        for (final attempt in _offlineLoginAttempts) {
          attempt['synced'] = true;
        }
        await _saveOfflineLoginAttempts();

        // Limpiar intentos sincronizados
        _offlineLoginAttempts.removeWhere(
          (attempt) => attempt['synced'] == true,
        );
        await _saveOfflineLoginAttempts();

        notifyListeners();
      }

      return success;
    } catch (e) {
      debugPrint('Error sincronizando datos offline: $e');
      return false;
    }
  }

  // Actualizar estado de conectividad
  void updateConnectionStatus(bool isOnline) {
    final wasOffline = _isOfflineMode;

    if (isOnline) {
      _isOfflineMode = false;
      _prefs.setBool(_offlineModeKey, false);

      // Si estaba offline y ahora está online, intentar sincronizar
      if (wasOffline) {
        syncOfflineData();
      }
    } else {
      _isOfflineMode = true;
      _prefs.setBool(_offlineModeKey, true);
    }

    notifyListeners();
  }

  // Forzar modo offline (útil para testing)
  Future<void> forceOfflineMode() async {
    _isOfflineMode = true;
    await _prefs.setBool(_offlineModeKey, true);
    notifyListeners();
  }

  // Forzar modo online (útil para testing)
  Future<void> forceOnlineMode() async {
    _isOfflineMode = false;
    await _prefs.setBool(_offlineModeKey, false);
    notifyListeners();
  }

  // Obtener estadísticas de uso offline
  Map<String, dynamic> getOfflineStats() {
    return {
      'isOfflineMode': _isOfflineMode,
      'offlineLoginAttempts': _offlineLoginAttempts.length,
      'pendingSyncCount':
          _offlineLoginAttempts.where((a) => a['synced'] == false).length,
      'lastOnlineLogin': _lastOnlineLogin?.toIso8601String(),
      'totalStorageSize': _estimateStorageSize(),
    };
  }

  // Estimar tamaño de almacenamiento
  int _estimateStorageSize() {
    try {
      final attemptsString = json.encode(_offlineLoginAttempts);
      return attemptsString.length;
    } catch (e) {
      return 0;
    }
  }

  // Limpiar todos los datos offline
  Future<void> clearAllOfflineData() async {
    try {
      _offlineLoginAttempts.clear();
      _lastOnlineLogin = null;

      await _prefs.remove(_offlineLoginKey);
      await _prefs.remove(_lastOnlineLoginKey);
      await _prefs.remove(_offlineModeKey);

      notifyListeners();
    } catch (e) {
      debugPrint('Error limpiando datos offline: $e');
    }
  }

  // Verificar si hay datos pendientes de sincronización
  bool hasPendingSync() {
    return _offlineLoginAttempts.any((attempt) => attempt['synced'] == false);
  }

  // Obtener datos pendientes de sincronización
  List<Map<String, dynamic>> getPendingSyncData() {
    return _offlineLoginAttempts
        .where((attempt) => attempt['synced'] == false)
        .toList();
  }
}
