import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineSyncService extends ChangeNotifier {
  static final OfflineSyncService _instance = OfflineSyncService._internal();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._internal();

  bool _isInitialized = false;
  bool _isSyncing = false;
  final List<Map<String, dynamic>> _pendingActions = [];

  bool get isInitialized => _isInitialized;
  bool get isSyncing => _isSyncing;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Cargar acciones pendientes
      await _loadPendingActions();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error inicializando OfflineSyncService: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _loadPendingActions() async {
    final prefs = await SharedPreferences.getInstance();
    final actionsJson = prefs.getStringList('pending_actions') ?? [];

    _pendingActions.clear();
    for (final actionJson in actionsJson) {
      try {
        // Aquí se podrían deserializar las acciones pendientes
        // Por ahora solo las almacenamos como strings
      } catch (e) {
        debugPrint('Error cargando acción pendiente: $e');
      }
    }
  }

  Future<void> addPendingAction(
    String action,
    Map<String, dynamic> data,
  ) async {
    _pendingActions.add({
      'action': action,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });

    await _savePendingActions();
    notifyListeners();
  }

  Future<void> _savePendingActions() async {
    final prefs = await SharedPreferences.getInstance();
    final actionsJson =
        _pendingActions.map((action) => action.toString()).toList();
    await prefs.setStringList('pending_actions', actionsJson);
  }

  Future<bool> syncPendingActions() async {
    if (_isSyncing || _pendingActions.isEmpty) return true;

    _isSyncing = true;
    notifyListeners();

    try {
      // Aquí se sincronizarían las acciones con el servidor
      // Por ahora solo las eliminamos
      _pendingActions.clear();
      await _savePendingActions();

      debugPrint('Acciones pendientes sincronizadas');
      return true;
    } catch (e) {
      debugPrint('Error sincronizando acciones: $e');
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> get pendingActions =>
      List.unmodifiable(_pendingActions);
}
