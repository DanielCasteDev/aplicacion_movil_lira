import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lira/src/core/services/auth_service.dart';
import 'package:lira/src/features/games/vocales_game/services/vocales_service.dart';
import 'package:lira/src/features/games/vocales_game/models/item_vocal.dart';

void main() {
  group('VocalesService Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await AuthService.logout();
    });

    test('should calculate age correctly', () {
      // Arrange
      final today = DateTime.now();
      final birthDate5YearsAgo = DateTime(today.year - 5, today.month, today.day);
      final birthDate10YearsAgo = DateTime(today.year - 10, today.month, today.day);

      // Act
      final age5 = VocalesService.calculateAge(birthDate5YearsAgo);
      final age10 = VocalesService.calculateAge(birthDate10YearsAgo);

      // Assert
      expect(age5, 5);
      expect(age10, 10);
    });

    test('should calculate age correctly for recent births', () {
      // Arrange
      final today = DateTime.now();
      final birthDate = DateTime(today.year, today.month, today.day);

      // Act
      final age = VocalesService.calculateAge(birthDate);

      // Assert
      expect(age, 0); // Born today
    });

    test('should return facil difficulty for age under 5', () {
      // Act
      final difficulty1 = VocalesService.getRecommendedDifficulty(3);
      final difficulty2 = VocalesService.getRecommendedDifficulty(4);

      // Assert
      expect(difficulty1, NivelDificultad.facil);
      expect(difficulty2, NivelDificultad.facil);
    });

    test('should return medio difficulty for age 5-7', () {
      // Act
      final difficulty5 = VocalesService.getRecommendedDifficulty(5);
      final difficulty6 = VocalesService.getRecommendedDifficulty(6);
      final difficulty7 = VocalesService.getRecommendedDifficulty(7);

      // Assert
      expect(difficulty5, NivelDificultad.medio);
      expect(difficulty6, NivelDificultad.medio);
      expect(difficulty7, NivelDificultad.medio);
    });

    test('should return dificil difficulty for age 8 and above', () {
      // Act
      final difficulty8 = VocalesService.getRecommendedDifficulty(8);
      final difficulty10 = VocalesService.getRecommendedDifficulty(10);
      final difficulty15 = VocalesService.getRecommendedDifficulty(15);

      // Assert
      expect(difficulty8, NivelDificultad.dificil);
      expect(difficulty10, NivelDificultad.dificil);
      expect(difficulty15, NivelDificultad.dificil);
    });

    test('should return null when saving progress without credentials', () async {
      // Act
      final result = await VocalesService.saveProgress(
        points: 100,
        levelsCompleted: 5,
        dificultad: NivelDificultad.facil,
      );

      // Assert
      expect(result, isNull);
    });

    test('should return null when getting profile without credentials', () async {
      // Act
      final result = await VocalesService.getChildProfile();

      // Assert
      expect(result, isNull);
    });

    test('should handle missing childId gracefully', () async {
      // Arrange
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'nombre': 'Test', 'correo': 'test@example.com'},
      );

      // Act
      final saveResult = await VocalesService.saveProgress(
        points: 100,
        levelsCompleted: 5,
        dificultad: NivelDificultad.facil,
      );

      final profileResult = await VocalesService.getChildProfile();

      // Assert
      expect(saveResult, isNull);
      expect(profileResult, isNull);
    });

    test('should work with different childId formats', () async {
      // Arrange - Test with id_niño
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'id_niño': 'child_123'},
      );

      // Act
      final result1 = await VocalesService.getChildProfile();

      // Assert
      expect(result1, isNull); // Mock will fail but doesn't throw

      // Arrange - Test with childId
      await AuthService.logout();
      await AuthService.saveUserSession(
        token: 'test_token',
        userData: {'childId': 'child_456'},
      );

      // Act
      final result2 = await VocalesService.getChildProfile();

      // Assert
      expect(result2, isNull); // Mock will fail but doesn't throw
    });

    test('should handle invalid date inputs', () {
      // Arrange
      final futureDate = DateTime.now().add(const Duration(days: 100));

      // Act
      final age = VocalesService.calculateAge(futureDate);

      // Assert
      expect(age, lessThan(0)); // Negative age for future dates
    });

    test('should recommend appropriate difficulty for edge cases', () {
      // Act & Assert
      expect(VocalesService.getRecommendedDifficulty(0), NivelDificultad.facil);
      expect(VocalesService.getRecommendedDifficulty(4), NivelDificultad.facil);
      expect(VocalesService.getRecommendedDifficulty(5), NivelDificultad.medio);
      expect(VocalesService.getRecommendedDifficulty(7), NivelDificultad.medio);
      expect(VocalesService.getRecommendedDifficulty(8), NivelDificultad.dificil);
      expect(VocalesService.getRecommendedDifficulty(100), NivelDificultad.dificil);
    });
  });
}

