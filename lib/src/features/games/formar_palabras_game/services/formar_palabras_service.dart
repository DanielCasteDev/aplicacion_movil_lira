import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/services/auth_service.dart';
import '../models/word_challenge.dart';

class FormarPalabrasService {
  static const String _baseUrl = 'https://api-lira.onrender.com/api';

  static Future<Map<String, dynamic>?> saveProgress({
    required int points,
    required int levelsCompleted,
    required Dificultad dificultad,
  }) async {
    try {
      final userData = await AuthService.getUserData();
      final token = await AuthService.getToken();

      if (userData == null || token == null) {
        print('No hay credenciales de usuario, saltando guardado de progreso');
        return null;
      }

      final childId =
          userData['id_niño'] ?? userData['childId'] ?? userData['_id'];
      if (childId == null) {
        print('No hay ID del niño disponible, saltando guardado de progreso');
        return null;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/child-progress'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'childId': childId,
          'gameData': {
            'gameName': 'FormaPalabras',
            'points': points,
            'levelsCompleted': levelsCompleted,
            'highestDifficulty': _getDifficultyString(dificultad),
            'lastPlayed': DateTime.now().toIso8601String(),
          },
          'totalPoints': points,
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        print('Error del servidor al guardar progreso: ${response.statusCode}');
        print('Respuesta del servidor: ${response.body}');
        return null;
      }

      print('Progreso guardado exitosamente');
      return json.decode(response.body);
    } catch (e) {
      print('Error al guardar progreso: $e');
      return null;
    }
  }

  static String _getDifficultyString(Dificultad dificultad) {
    switch (dificultad) {
      case Dificultad.facil:
        return 'fácil';
      case Dificultad.medio:
        return 'medio';
      case Dificultad.dificil:
        return 'difícil';
    }
  }
}
