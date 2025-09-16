import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // URL base de tu API real en Render
  static const String _baseUrl = 'https://api-lira.onrender.com/api';

  // Guardar token y datos del usuario
  static Future<void> saveUserSession({
    required String token,
    required Map<String, dynamic> userData,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, json.encode(userData));
  }

  // Obtener token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Obtener datos del usuario
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(_userKey);
    if (userDataString != null) {
      return json.decode(userDataString);
    }
    return null;
  }

  // Verificar si el usuario está autenticado
  static Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Cerrar sesión (limpiar datos)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // Obtener header de autorización para peticiones API
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Método de login real
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Hacer petición real a tu API
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'correo': email, 'contraseña': password}),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // Login exitoso
        final userData = responseData['user'];
        final token = responseData['token'];

        // Guardar sesión
        await saveUserSession(token: token, userData: userData);

        return {
          'success': true,
          'message': responseData['message'],
          'user': userData,
        };
      } else {
        // Error en el login
        return {
          'success': false,
          'message': responseData['message'] ?? 'Error en el login',
        };
      }
    } catch (e) {
      // Error de conexión
      return {
        'success': false,
        'message': 'Error de conexión. Verifica tu internet.',
      };
    }
  }

  // Método de registro real
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    String? childName,
  }) async {
    try {
      // Hacer petición real a tu API
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'correo': email,
          'contraseña': password,
          'nombre': name,
          'childName': childName,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Registro exitoso
        final userData = responseData['user'];
        final token = responseData['token'];

        // Guardar sesión
        await saveUserSession(token: token, userData: userData);

        return {
          'success': true,
          'message': responseData['message'],
          'user': userData,
        };
      } else {
        // Error en el registro
        return {
          'success': false,
          'message': responseData['message'] ?? 'Error en el registro',
        };
      }
    } catch (e) {
      // Error de conexión
      return {
        'success': false,
        'message': 'Error de conexión. Verifica tu internet.',
      };
    }
  }

  // Método de reset password real
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
  }) async {
    try {
      // Hacer petición real a tu API
      final response = await http.post(
        Uri.parse('$_baseUrl/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'correo': email}),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message':
              responseData['message'] ??
              'Error al enviar email de recuperación',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión. Verifica tu internet.',
      };
    }
  }

  // Obtener información específica del usuario
  Future<String?> getUserId() async {
    final userData = await getUserData();
    return userData?['id_usuario'];
  }

  Future<String?> getUserName() async {
    final userData = await getUserData();
    return userData?['nombre'];
  }

  Future<String?> getUserEmail() async {
    final userData = await getUserData();
    return userData?['correo'];
  }

  Future<String?> getUserRole() async {
    final userData = await getUserData();
    return userData?['role'];
  }

  Future<String?> getChildId() async {
    final userData = await getUserData();
    return userData?['id_niño'];
  }
}
