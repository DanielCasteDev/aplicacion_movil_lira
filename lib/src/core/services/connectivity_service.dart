import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'notification_service.dart';

class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  final NotificationService _notificationService = NotificationService();

  bool _isOnline = true;
  bool _isInitialized = false;

  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    debugPrint('🚀 Inicializando ConnectivityService...');

    try {
      // Inicializar servicio de notificaciones
      await _notificationService.initialize();

      // Verificar estado inicial
      final result = await _connectivity.checkConnectivity();
      debugPrint('🔍 Estado inicial de conectividad: $result');
      _updateConnectionStatus(result);

      // Escuchar cambios de conectividad
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        (result) {
          debugPrint('📡 Cambio de conectividad detectado: $result');
          _updateConnectionStatus(result);
        },
        onError: (error) {
          debugPrint('❌ Error en conectividad: $error');
          _updateConnectionStatus(ConnectivityResult.none);
        },
      );

      _isInitialized = true;
      debugPrint('✅ ConnectivityService inicializado correctamente');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error inicializando ConnectivityService: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  void _updateConnectionStatus(ConnectivityResult result) {
    final wasOnline = _isOnline;

    debugPrint('🔄 Estado de conectividad detectado: $result');

    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        _isOnline = true;
        debugPrint('✅ Conexión detectada: $result');
        break;
      case ConnectivityResult.none:
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.vpn:
      case ConnectivityResult.other:
        _isOnline = false;
        debugPrint('❌ Sin conexión: $result');
        break;
    }

    debugPrint('📊 Estado anterior: $wasOnline, Estado actual: $_isOnline');

    if (wasOnline != _isOnline) {
      debugPrint('🔄 Cambio de estado detectado! Notificando listeners...');

      // Agregar notificación solo si ya estaba inicializado
      if (_isInitialized) {
        _notificationService.addConnectionNotification(_isOnline);
      }

      notifyListeners();
    }
  }

  Future<bool> checkConnection() async {
    debugPrint('🔍 Verificando conexión manualmente...');

    try {
      final result = await _connectivity.checkConnectivity();
      debugPrint('📊 Resultado de verificación manual: $result');
      _updateConnectionStatus(result);
      return _isOnline;
    } catch (e) {
      debugPrint('❌ Error verificando conexión: $e');
      _isOnline = false;
      notifyListeners();
      return false;
    }
  }

  // Método para forzar la verificación y notificar cambios
  Future<void> forceCheckConnection() async {
    debugPrint('🔄 Forzando verificación de conexión...');
    await checkConnection();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
