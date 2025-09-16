import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ConnectionNotification {
  final String message;
  final DateTime timestamp;
  final bool isOnline;
  final String id;

  ConnectionNotification({
    required this.message,
    required this.timestamp,
    required this.isOnline,
    required this.id,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isOnline': isOnline,
    };
  }

  factory ConnectionNotification.fromJson(Map<String, dynamic> json) {
    return ConnectionNotification(
      id: json['id'],
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      isOnline: json['isOnline'],
    );
  }
}

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final List<ConnectionNotification> _notifications = [];
  bool _notificationsEnabled = true;

  List<ConnectionNotification> get notifications =>
      List.unmodifiable(_notifications);
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> initialize() async {
    await _loadNotifications();
    await _loadSettings();
  }

  Future<void> _loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson =
          prefs.getStringList('connection_notifications') ?? [];

      _notifications.clear();
      for (final notificationJson in notificationsJson) {
        try {
          final notification = ConnectionNotification.fromJson(
            json.decode(notificationJson),
          );
          _notifications.add(notification);
        } catch (e) {
          debugPrint('Error cargando notificación: $e');
        }
      }

      // Ordenar por fecha más reciente
      _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      notifyListeners();
    } catch (e) {
      debugPrint('Error cargando notificaciones: $e');
    }
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson =
          _notifications
              .map((notification) => json.encode(notification.toJson()))
              .toList();
      await prefs.setStringList('connection_notifications', notificationsJson);
    } catch (e) {
      debugPrint('Error guardando notificaciones: $e');
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    } catch (e) {
      debugPrint('Error cargando configuración de notificaciones: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', _notificationsEnabled);
    } catch (e) {
      debugPrint('Error guardando configuración de notificaciones: $e');
    }
  }

  Future<void> addConnectionNotification(bool isOnline) async {
    if (!_notificationsEnabled) return;

    final now = DateTime.now();
    final id = '${now.millisecondsSinceEpoch}';

    String message;
    if (isOnline) {
      message = 'Conexión a internet recuperada';
    } else {
      message = 'Conexión a internet perdida';
    }

    final notification = ConnectionNotification(
      id: id,
      message: message,
      timestamp: now,
      isOnline: isOnline,
    );

    _notifications.insert(0, notification);

    // Mantener solo las últimas 50 notificaciones
    if (_notifications.length > 50) {
      _notifications.removeRange(50, _notifications.length);
    }

    await _saveNotifications();
    notifyListeners();

    debugPrint('📱 Notificación agregada: ${notification.message}');
  }

  Future<void> clearNotifications() async {
    _notifications.clear();
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> toggleNotifications(bool enabled) async {
    _notificationsEnabled = enabled;
    await _saveSettings();
    notifyListeners();
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Ahora';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    } else {
      return '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  List<ConnectionNotification> getRecentNotifications(int count) {
    return _notifications.take(count).toList();
  }

  int get unreadCount {
    // Por ahora todas las notificaciones se consideran leídas
    // Se puede implementar lógica de no leídas más adelante
    return 0;
  }
}
