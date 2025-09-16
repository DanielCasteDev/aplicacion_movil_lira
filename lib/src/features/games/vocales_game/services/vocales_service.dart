import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/services/auth_service.dart';
import '../models/item_vocal.dart';

class VocalesService {
  static const String _baseUrl = 'https://api-lira.onrender.com/api';

  static Future<Map<String, dynamic>?> saveProgress({
    required int points,
    required int levelsCompleted,
    required NivelDificultad dificultad,
  }) async {
    try {
      final userData = await AuthService.getUserData();
      final token = await AuthService.getToken();

      print('=== DEBUG SAVE PROGRESS ===');
      print('Token: ${token != null ? "Sí disponible" : "No disponible"}');
      print('UserData: $userData');

      if (userData != null) {
        print('Claves en userData: ${userData.keys.toList()}');
        print('id_niño: ${userData['id_niño']}');
        print('childId: ${userData['childId']}');
        print('_id: ${userData['_id']}');
        print('id_usuario: ${userData['id_usuario']}');
      }

      if (userData == null || token == null) {
        print('No hay credenciales de usuario, saltando guardado de progreso');
        return null;
      }

      // Intentar múltiples formas de obtener el childId
      final childId =
          userData['id_niño'] ?? userData['childId'] ?? userData['_id'];
      if (childId == null) {
        print(
          'No hay ID del niño disponible en ningún formato, saltando guardado de progreso',
        );
        return null;
      }

      print('Usando childId: $childId');

      final response = await http.post(
        Uri.parse('$_baseUrl/child-progress'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'childId': childId,
          'gameData': {
            'gameName': 'VocalesJuego',
            'points': points,
            'levelsCompleted': levelsCompleted,
            'highestDifficulty': _getDifficultyString(dificultad),
            'lastPlayed': DateTime.now().toIso8601String(),
          },
          'totalPoints': points,
        }),
      );

      if (!response.ok) {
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

  static Future<Map<String, dynamic>?> getChildProfile() async {
    try {
      final userData = await AuthService.getUserData();
      final token = await AuthService.getToken();

      print('=== DEBUG GET PROFILE ===');
      print('Token: ${token != null ? "Sí disponible" : "No disponible"}');
      print('UserData: $userData');

      if (userData == null || token == null) {
        print('No hay credenciales de usuario');
        return null;
      }

      // Intentar múltiples formas de obtener el childId
      final childId =
          userData['id_niño'] ?? userData['childId'] ?? userData['_id'];
      if (childId == null) {
        print('No hay ID del niño en userData');
        return null;
      }

      print('Obteniendo perfil para childId: $childId');

      final response = await http.get(
        Uri.parse('$_baseUrl/child-profile/$childId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!response.ok) {
        print('Error del servidor al obtener perfil: ${response.statusCode}');
        print('Respuesta del servidor: ${response.body}');
        return null;
      }

      return json.decode(response.body);
    } catch (e) {
      print('Error al obtener perfil del niño: $e');
      return null;
    }
  }

  static int calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  static NivelDificultad getRecommendedDifficulty(int age) {
    if (age < 5) return NivelDificultad.facil;
    if (age < 8) return NivelDificultad.medio;
    return NivelDificultad.dificil;
  }

  static String _getDifficultyString(NivelDificultad dificultad) {
    switch (dificultad) {
      case NivelDificultad.facil:
        return 'fácil';
      case NivelDificultad.medio:
        return 'medio';
      case NivelDificultad.dificil:
        return 'difícil';
    }
  }
}

extension on http.Response {
  bool get ok => statusCode >= 200 && statusCode < 300;
}
