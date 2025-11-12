import 'package:flutter_test/flutter_test.dart';
import 'package:lira/src/features/games/formar_palabras_game/models/word_challenge.dart';

void main() {
  group('WordChallenge Tests', () {
    test('should create WordChallenge with all properties', () {
      // Arrange & Act
      final challenge = WordChallenge(
        word: 'TEST',
        image: 'https://example.com/image.jpg',
        letters: ['T', 'E', 'S', 'T', 'A', 'R'],
        hint: 'This is a test hint',
        dificultad: Dificultad.facil,
      );

      // Assert
      expect(challenge.word, 'TEST');
      expect(challenge.image, 'https://example.com/image.jpg');
      expect(challenge.letters, ['T', 'E', 'S', 'T', 'A', 'R']);
      expect(challenge.hint, 'This is a test hint');
      expect(challenge.dificultad, Dificultad.facil);
    });

    test('should handle different difficulty levels', () {
      // Act
      final facil = WordChallenge(
        word: 'SOL',
        image: 'image.jpg',
        letters: ['S', 'O', 'L'],
        hint: 'Hint',
        dificultad: Dificultad.facil,
      );

      final medio = WordChallenge(
        word: 'MESA',
        image: 'image.jpg',
        letters: ['M', 'E', 'S', 'A'],
        hint: 'Hint',
        dificultad: Dificultad.medio,
      );

      final dificil = WordChallenge(
        word: 'VENTANA',
        image: 'image.jpg',
        letters: ['V', 'E', 'N', 'T', 'A', 'N', 'A'],
        hint: 'Hint',
        dificultad: Dificultad.dificil,
      );

      // Assert
      expect(facil.dificultad, Dificultad.facil);
      expect(medio.dificultad, Dificultad.medio);
      expect(dificil.dificultad, Dificultad.dificil);
    });

    test('should verify word letters are in letters array', () {
      // Act
      final challenge = WordChallenge(
        word: 'SOL',
        image: 'image.jpg',
        letters: ['S', 'O', 'L', 'A', 'N', 'T'],
        hint: 'Hint',
        dificultad: Dificultad.facil,
      );

      // Assert
      expect(challenge.letters, contains('S'));
      expect(challenge.letters, contains('O'));
      expect(challenge.letters, contains('L'));
    });

    test('should handle special characters', () {
      // Act
      final challenge = WordChallenge(
        word: 'RÍO',
        image: 'image.jpg',
        letters: ['R', 'Í', 'O', 'M', 'N'],
        hint: 'Hint',
        dificultad: Dificultad.medio,
      );

      // Assert
      expect(challenge.word, 'RÍO');
      expect(challenge.letters, contains('Í'));
    });
  });

  group('WordChallenges Tests', () {
    test('should have challenges defined', () {
      // Assert
      expect(WordChallenges.challenges, isNotEmpty);
    });

    test('should get challenges by difficulty facil', () {
      // Act
      final facilChallenges = WordChallenges.getByDificultad(Dificultad.facil);

      // Assert
      expect(facilChallenges, isNotEmpty);
      for (final challenge in facilChallenges) {
        expect(challenge.dificultad, Dificultad.facil);
      }
    });

    test('should get challenges by difficulty medio', () {
      // Act
      final medioChallenges = WordChallenges.getByDificultad(Dificultad.medio);

      // Assert
      expect(medioChallenges, isNotEmpty);
      for (final challenge in medioChallenges) {
        expect(challenge.dificultad, Dificultad.medio);
      }
    });

    test('should get challenges by difficulty dificil', () {
      // Act
      final dificilChallenges = WordChallenges.getByDificultad(Dificultad.dificil);

      // Assert
      expect(dificilChallenges, isNotEmpty);
      for (final challenge in dificilChallenges) {
        expect(challenge.dificultad, Dificultad.dificil);
      }
    });

    test('should have all challenges with valid properties', () {
      // Act
      final allChallenges = WordChallenges.challenges;

      // Assert
      for (final challenge in allChallenges) {
        expect(challenge.word, isNotEmpty);
        expect(challenge.image, isNotEmpty);
        expect(challenge.letters, isNotEmpty);
        expect(challenge.hint, isNotEmpty);
        expect(challenge.letters.length, greaterThanOrEqualTo(challenge.word.length));
      }
    });

    test('should have challenges for all difficulty levels', () {
      // Act
      final facilCount = WordChallenges.getByDificultad(Dificultad.facil).length;
      final medioCount = WordChallenges.getByDificultad(Dificultad.medio).length;
      final dificilCount = WordChallenges.getByDificultad(Dificultad.dificil).length;

      // Assert
      expect(facilCount, greaterThan(0));
      expect(medioCount, greaterThan(0));
      expect(dificilCount, greaterThan(0));
    });

    test('should have reasonable word lengths per difficulty', () {
      // Act
      final facilWords = WordChallenges.getByDificultad(Dificultad.facil);
      final medioWords = WordChallenges.getByDificultad(Dificultad.medio);
      final dificilWords = WordChallenges.getByDificultad(Dificultad.dificil);

      // Assert
      for (final challenge in facilWords) {
        expect(challenge.word.length, lessThanOrEqualTo(5)); // Short words for easy
      }

      for (final challenge in medioWords) {
        expect(challenge.word.length, lessThanOrEqualTo(5)); // Medium words
      }

      for (final challenge in dificilWords) {
        expect(challenge.word.length, greaterThanOrEqualTo(4)); // Longer words for hard
      }
    });

    test('should not have duplicate challenges', () {
      // Act
      final allChallenges = WordChallenges.challenges;
      final words = allChallenges.map((c) => c.word).toList();

      // Assert
      expect(words.toSet().length, equals(words.length)); // No duplicates
    });
  });
}

