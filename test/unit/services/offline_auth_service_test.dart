import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lira/src/core/services/offline_auth_service.dart';
import 'package:lira/src/core/services/auth_service.dart';

void main() {
  group('OfflineAuthService Tests', () {
    late OfflineAuthService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = OfflineAuthService();
    });

    tearDown(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await service.clearAllOfflineData();
    });

    test('should initialize correctly', () async {
      // Act
      await service.initialize();

      // Assert
      expect(service.isInitialized, true);
    });

    test('should have offline mode false initially', () async {
      // Arrange
      await service.initialize();

      // Assert
      expect(service.isOfflineMode, false);
    });

    test('should be a singleton instance', () {
      // Arrange & Act
      final instance1 = OfflineAuthService();
      final instance2 = OfflineAuthService();

      // Assert
      expect(instance1, same(instance2));
    });

    test('should return empty offline login attempts initially', () async {
      // Arrange
      await service.initialize();

      // Assert
      expect(service.offlineLoginAttempts, isEmpty);
    });

    test('should add offline login attempt', () async {
      // Arrange
      await service.initialize();
      final userData = {'email': 'test@example.com', 'name': 'Test User'};

      // Act
      await service.addOfflineLoginAttempt(userData);

      // Assert
      expect(service.offlineLoginAttempts.length, 1);
      expect(service.offlineLoginAttempts[0]['userData'], userData);
      expect(service.offlineLoginAttempts[0]['synced'], false);
      expect(service.offlineLoginAttempts[0]['type'], 'login');
    });

    test('should return false when cannot login offline', () async {
      // Arrange
      await service.initialize();

      // Act
      final canLogin = await service.canLoginOffline();

      // Assert
      expect(canLogin, false);
    });

    test('should return true when can login offline', () async {
      // Arrange
      await service.initialize();
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'id': '123'},
      );

      // Act
      final canLogin = await service.canLoginOffline();

      // Assert
      expect(canLogin, true);
    });

    test('should attempt offline login successfully', () async {
      // Arrange
      await service.initialize();
      await AuthService.saveUserSession(
        token: 'valid_token',
        userData: {'id': '123'},
      );

      // Act
      final result = await service.attemptOfflineLogin();

      // Assert
      expect(result, true);
      expect(service.isOfflineMode, true);
    });

    test('should force offline mode', () async {
      // Arrange
      await service.initialize();

      // Act
      await service.forceOfflineMode();

      // Assert
      expect(service.isOfflineMode, true);
    });

    test('should force online mode', () async {
      // Arrange
      await service.initialize();
      await service.forceOfflineMode();
      expect(service.isOfflineMode, true);

      // Act
      await service.forceOnlineMode();

      // Assert
      expect(service.isOfflineMode, false);
    });

    test('should mark online login', () async {
      // Arrange
      await service.initialize();
      await service.forceOfflineMode();
      expect(service.isOfflineMode, true);

      // Act
      await service.markOnlineLogin();

      // Assert
      expect(service.isOfflineMode, false);
      expect(service.lastOnlineLogin, isNotNull);
    });

    test('should return offline stats', () async {
      // Arrange
      await service.initialize();
      await service.addOfflineLoginAttempt({'email': 'test@example.com'});

      // Act
      final stats = service.getOfflineStats();

      // Assert
      expect(stats['isOfflineMode'], isA<bool>());
      expect(stats['offlineLoginAttempts'], 1);
      expect(stats['pendingSyncCount'], 1);
      expect(stats['totalStorageSize'], isA<int>());
    });

    test('should check has pending sync', () async {
      // Arrange
      await service.initialize();
      expect(service.hasPendingSync(), false);

      await service.addOfflineLoginAttempt({'email': 'test@example.com'});

      // Act & Assert
      expect(service.hasPendingSync(), true);
    });

    test('should get pending sync data', () async {
      // Arrange
      await service.initialize();
      final userData = {'email': 'test@example.com'};
      await service.addOfflineLoginAttempt(userData);

      // Act
      final pendingData = service.getPendingSyncData();

      // Assert
      expect(pendingData.length, 1);
      expect(pendingData[0]['userData'], userData);
    });

    test('should clear all offline data', () async {
      // Arrange
      await service.initialize();
      await service.addOfflineLoginAttempt({'email': 'test@example.com'});
      await service.markOnlineLogin();
      expect(service.offlineLoginAttempts.length, 1);

      // Act
      await service.clearAllOfflineData();

      // Assert
      expect(service.offlineLoginAttempts, isEmpty);
      expect(service.lastOnlineLogin, isNull);
    });

    test('should sync offline data', () async {
      // Arrange
      await service.initialize();
      await service.addOfflineLoginAttempt({'email': 'test@example.com'});
      expect(service.hasPendingSync(), true);

      // Act
      final result = await service.syncOfflineData();

      // Assert
      expect(result, isA<bool>());
    });
  });
}

