import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lira/src/core/services/offline_sync_service.dart';

void main() {
  group('OfflineSyncService Tests', () {
    setUp(() async {
      // Limpiar SharedPreferences antes de cada test
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    });

    test('should initialize correctly', () async {
      // Arrange & Act
      final service = OfflineSyncService();
      await service.initialize();

      // Assert
      expect(service.isInitialized, true);
      expect(service.isSyncing, false);
    });

    test('should not reinitialize if already initialized', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();

      // Act
      await service.initialize();

      // Assert
      expect(service.isInitialized, true);
    });

    test('should add pending action', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();

      // Act
      await service.addPendingAction('test_action', {'key': 'value'});

      // Assert
      expect(service.pendingActions.length, 1);
      expect(service.pendingActions[0]['action'], 'test_action');
      expect(service.pendingActions[0]['data'], {'key': 'value'});
      expect(service.pendingActions[0]['timestamp'], isA<int>());
    });

    test('should sync pending actions successfully', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();
      await service.addPendingAction('action1', {'key1': 'value1'});
      await service.addPendingAction('action2', {'key2': 'value2'});

      // Act
      final result = await service.syncPendingActions();

      // Assert
      expect(result, true);
      expect(service.pendingActions, isEmpty);
      expect(service.isSyncing, false);
    });

    test('should return true when syncing with no pending actions', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();

      // Act
      final result = await service.syncPendingActions();

      // Assert
      expect(result, true);
      expect(service.isSyncing, false);
    });

    test('should set isSyncing flag during sync', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();
      await service.addPendingAction('action', {'key': 'value'});

      // Act
      final syncFuture = service.syncPendingActions();

      // Assert (estado intermedio)
      expect(service.isSyncing, true);

      // Wait for completion
      await syncFuture;
      expect(service.isSyncing, false);
    });

    test('pendingActions should return unmodifiable list', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();

      // Act
      final actions = service.pendingActions;

      // Assert
      expect(() => actions.add({'test': 'data'}), throwsA(isA<UnsupportedError>()));
    });

    test('should handle multiple pending actions', () async {
      // Arrange
      final service = OfflineSyncService();
      await service.initialize();

      // Act
      for (int i = 0; i < 5; i++) {
        await service.addPendingAction('action_$i', {'index': i});
      }

      // Assert
      expect(service.pendingActions.length, greaterThanOrEqualTo(5));
    });
  });
}
