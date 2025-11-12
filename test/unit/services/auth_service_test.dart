import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lira/src/core/services/auth_service.dart';

void main() {
  group('AuthService Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await AuthService.logout();
    });

    test('should save and retrieve token', () async {
      // Arrange
      const testToken = 'test_auth_token_12345';

      // Act
      await AuthService.saveUserSession(
        token: testToken,
        userData: {'id': '123', 'nombre': 'Test User'},
      );

      final retrievedToken = await AuthService.getToken();

      // Assert
      expect(retrievedToken, testToken);
    });

    test('should save and retrieve user data', () async {
      // Arrange
      final testUserData = {
        'id': '123',
        'nombre': 'Test User',
        'correo': 'test@example.com',
      };

      // Act
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: testUserData,
      );

      final retrievedUserData = await AuthService.getUserData();

      // Assert
      expect(retrievedUserData, isNotNull);
      expect(retrievedUserData!['id'], '123');
      expect(retrievedUserData['nombre'], 'Test User');
      expect(retrievedUserData['correo'], 'test@example.com');
    });

    test('should return true when authenticated', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'valid_token',
        userData: {'id': '123'},
      );

      // Act
      final isAuthenticated = await AuthService.isAuthenticated();

      // Assert
      expect(isAuthenticated, true);
    });

    test('should return false when not authenticated', () async {
      // Act
      final isAuthenticated = await AuthService.isAuthenticated();

      // Assert
      expect(isAuthenticated, false);
    });

    test('should return false when token is empty', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: '',
        userData: {'id': '123'},
      );

      // Act
      final isAuthenticated = await AuthService.isAuthenticated();

      // Assert
      expect(isAuthenticated, false);
    });

    test('should logout successfully', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'id': '123'},
      );

      // Act
      await AuthService.logout();

      // Assert
      final token = await AuthService.getToken();
      final userData = await AuthService.getUserData();
      expect(token, isNull);
      expect(userData, isNull);
    });

    test('should return auth headers with token', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'id': '123'},
      );

      // Act
      final headers = await AuthService.getAuthHeaders();

      // Assert
      expect(headers['Content-Type'], 'application/json');
      expect(headers['Authorization'], 'Bearer test_token');
    });

    test('should return headers without authorization when not authenticated', () async {
      // Act
      final headers = await AuthService.getAuthHeaders();

      // Assert
      expect(headers['Content-Type'], 'application/json');
      expect(headers.containsKey('Authorization'), false);
    });

    test('should return null token when not set', () async {
      // Act
      final token = await AuthService.getToken();

      // Assert
      expect(token, isNull);
    });

    test('should return null user data when not set', () async {
      // Act
      final userData = await AuthService.getUserData();

      // Assert
      expect(userData, isNull);
    });

    test('should get user ID', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'id_usuario': 'user_123'},
      );
      final authService = AuthService();

      // Act
      final userId = await authService.getUserId();

      // Assert
      expect(userId, 'user_123');
    });

    test('should get user name', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'nombre': 'John Doe'},
      );
      final authService = AuthService();

      // Act
      final userName = await authService.getUserName();

      // Assert
      expect(userName, 'John Doe');
    });

    test('should get user email', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'correo': 'user@example.com'},
      );
      final authService = AuthService();

      // Act
      final userEmail = await authService.getUserEmail();

      // Assert
      expect(userEmail, 'user@example.com');
    });

    test('should get user role', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'role': 'admin'},
      );
      final authService = AuthService();

      // Act
      final userRole = await authService.getUserRole();

      // Assert
      expect(userRole, 'admin');
    });

    test('should get child ID', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'id_niño': 'child_123'},
      );
      final authService = AuthService();

      // Act
      final childId = await authService.getChildId();

      // Assert
      expect(childId, 'child_123');
    });

    test('should return null for missing fields', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {},
      );
      final authService = AuthService();

      // Act & Assert
      expect(await authService.getUserId(), isNull);
      expect(await authService.getUserName(), isNull);
      expect(await authService.getUserEmail(), isNull);
      expect(await authService.getUserRole(), isNull);
      expect(await authService.getChildId(), isNull);
    });
  });
}

