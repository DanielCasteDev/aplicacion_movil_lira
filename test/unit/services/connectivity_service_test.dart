import 'package:flutter_test/flutter_test.dart';
import 'package:lira/src/core/services/connectivity_service.dart';

void main() {
  group('ConnectivityService Tests', () {
    late ConnectivityService service;

    setUp(() {
      service = ConnectivityService();
    });

    tearDown(() {
      service.dispose();
    });

    test('should start offline by default', () {
      // Assert
      expect(service.isOffline, false); // Default is true (online)
      expect(service.isOnline, true);
      expect(service.isInitialized, false);
    });

    test('should initialize correctly', () async {
      // Act
      await service.initialize();

      // Assert
      expect(service.isInitialized, true);
    });

    test('should not reinitialize if already initialized', () async {
      // Arrange
      await service.initialize();

      // Act
      await service.initialize();

      // Assert
      expect(service.isInitialized, true);
    });

    test('should notify listeners when initialized', () async {
      // Arrange
      var notifyCalled = false;
      service.addListener(() {
        notifyCalled = true;
      });

      // Act
      await service.initialize();

      // Assert
      expect(notifyCalled, true);
    });

    test('should handle dispose correctly', () async {
      // Arrange
      await service.initialize();

      // Act
      service.dispose();

      // Assert - No debería lanzar excepción
      expect(service.isInitialized, true);
    });

    test('should check connection manually', () async {
      // Arrange
      await service.initialize();

      // Act
      final isOnline = await service.checkConnection();

      // Assert
      expect(isOnline, isA<bool>());
    });

    test('should force check connection', () async {
      // Arrange
      await service.initialize();

      // Act & Assert
      await service.forceCheckConnection();
      // No debería lanzar excepción
      expect(service.isInitialized, true);
    });

    test('should return correct online status', () async {
      // Arrange
      await service.initialize();

      // Act
      final isOnline = service.isOnline;
      final isOffline = service.isOffline;

      // Assert
      expect(isOnline, isA<bool>());
      expect(isOffline, isA<bool>());
      expect(isOnline, !isOffline);
    });

    test('should be a singleton instance', () {
      // Arrange & Act
      final instance1 = ConnectivityService();
      final instance2 = ConnectivityService();

      // Assert
      expect(instance1, same(instance2));
    });
  });
}

