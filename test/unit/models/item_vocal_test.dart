import 'package:flutter_test/flutter_test.dart';
import 'package:lira/src/features/games/vocales_game/models/item_vocal.dart';

void main() {
  group('ItemVocal Tests', () {
    test('should create ItemVocal with all properties', () {
      // Arrange & Act
      final item = ItemVocal(
        nombre: 'Test Item',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      );

      // Assert
      expect(item.nombre, 'Test Item');
      expect(item.imagen, '🦁');
      expect(item.vocal, 'A');
      expect(item.tipo, TipoItem.animal);
      expect(item.dificultad, NivelDificultad.facil);
    });

    test('should return correct difficulty numerica', () {
      // Arrange & Act
      final itemFacil = ItemVocal(
        nombre: 'Test',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      );

      final itemMedio = ItemVocal(
        nombre: 'Test',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      );

      final itemDificil = ItemVocal(
        nombre: 'Test',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.dificil,
      );

      // Assert
      expect(itemFacil.dificultadNumerica, 1);
      expect(itemMedio.dificultadNumerica, 2);
      expect(itemDificil.dificultadNumerica, 3);
    });

    test('should convert to JSON correctly', () {
      // Arrange
      final item = ItemVocal(
        nombre: 'Test Item',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      );

      // Act
      final json = item.toJson();

      // Assert
      expect(json['nombre'], 'Test Item');
      expect(json['imagen'], '🦁');
      expect(json['vocal'], 'A');
      expect(json['tipo'], 'animal');
      expect(json['dificultad'], 'facil');
    });

    test('should create from JSON correctly', () {
      // Arrange
      final json = {
        'nombre': 'Test Item',
        'imagen': '🦁',
        'vocal': 'A',
        'tipo': 'animal',
        'dificultad': 'facil',
      };

      // Act
      final item = ItemVocal.fromJson(json);

      // Assert
      expect(item.nombre, 'Test Item');
      expect(item.imagen, '🦁');
      expect(item.vocal, 'A');
      expect(item.tipo, TipoItem.animal);
      expect(item.dificultad, NivelDificultad.facil);
    });

    test('should handle all item types', () {
      // Act
      final animal = ItemVocal(
        nombre: 'Animal',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      );

      final objeto = ItemVocal(
        nombre: 'Objeto',
        imagen: '⭐',
        vocal: 'E',
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.facil,
      );

      // Assert
      expect(animal.tipo, TipoItem.animal);
      expect(objeto.tipo, TipoItem.objeto);
    });

    test('should handle all difficulty levels', () {
      // Act
      final facil = ItemVocal(
        nombre: 'Test',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      );

      final medio = ItemVocal(
        nombre: 'Test',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      );

      final dificil = ItemVocal(
        nombre: 'Test',
        imagen: '🦁',
        vocal: 'A',
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.dificil,
      );

      // Assert
      expect(facil.dificultad, NivelDificultad.facil);
      expect(medio.dificultad, NivelDificultad.medio);
      expect(dificil.dificultad, NivelDificultad.dificil);
    });
  });

  group('ItemsVocales Tests', () {
    test('should get items by difficulty', () {
      // Act
      final itemsFacil = ItemsVocales.getItemsPorDificultad(NivelDificultad.facil);
      final itemsMedio = ItemsVocales.getItemsPorDificultad(NivelDificultad.medio);
      final itemsDificil = ItemsVocales.getItemsPorDificultad(NivelDificultad.dificil);

      // Assert
      expect(itemsFacil, isNotEmpty);
      expect(itemsMedio, isNotEmpty);
      expect(itemsDificil, isNotEmpty);

      // Verify all items have correct difficulty
      for (final item in itemsFacil) {
        expect(item.dificultad, NivelDificultad.facil);
      }
      for (final item in itemsMedio) {
        expect(item.dificultad, NivelDificultad.medio);
      }
      for (final item in itemsDificil) {
        expect(item.dificultad, NivelDificultad.dificil);
      }
    });

    test('should have correct number of questions per level', () {
      // Act
      final preguntasFacil = ItemsVocales.preguntasPorNivel[NivelDificultad.facil];
      final preguntasMedio = ItemsVocales.preguntasPorNivel[NivelDificultad.medio];
      final preguntasDificil = ItemsVocales.preguntasPorNivel[NivelDificultad.dificil];

      // Assert
      expect(preguntasFacil, 5);
      expect(preguntasMedio, 7);
      expect(preguntasDificil, 10);
    });

    test('should return correct available vowels for facil', () {
      // Act
      final vocales = ItemsVocales.getVocalesDisponibles(NivelDificultad.facil);

      // Assert
      expect(vocales, ['A', 'E', 'I', 'O']);
      expect(vocales.length, 4);
      expect(vocales, isNot(contains('U')));
    });

    test('should return correct available vowels for medio', () {
      // Act
      final vocales = ItemsVocales.getVocalesDisponibles(NivelDificultad.medio);

      // Assert
      expect(vocales, ['A', 'E', 'I', 'O', 'U']);
      expect(vocales.length, 5);
    });

    test('should return correct available vowels for dificil', () {
      // Act
      final vocales = ItemsVocales.getVocalesDisponibles(NivelDificultad.dificil);

      // Assert
      expect(vocales, ['A', 'E', 'I', 'O', 'U']);
      expect(vocales.length, 5);
    });

    test('should contain valid items with images and names', () {
      // Act
      final items = ItemsVocales.getItemsPorDificultad(NivelDificultad.facil);

      // Assert
      for (final item in items) {
        expect(item.nombre, isNotEmpty);
        expect(item.imagen, isNotEmpty);
        expect(item.vocal, isNotEmpty);
        expect(['A', 'E', 'I', 'O', 'U', 'Á', 'É', 'Í', 'Ó', 'Ú'], contains(item.vocal));
      }
    });

    test('should have adequate items for questions required', () {
      // Act
      final itemsFacil = ItemsVocales.getItemsPorDificultad(NivelDificultad.facil);
      final preguntasFacil = ItemsVocales.preguntasPorNivel[NivelDificultad.facil]!;

      // Assert
      expect(itemsFacil.length, greaterThanOrEqualTo(preguntasFacil));
    });
  });
}






