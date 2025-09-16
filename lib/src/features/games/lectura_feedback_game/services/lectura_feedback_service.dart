import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../../../../core/services/auth_service.dart';
import '../models/texto_lectura.dart';

class LecturaFeedbackService {
  static const String _baseUrl = 'https://api-lira.onrender.com/api';

  // Obtener textos de lectura por nivel y edad
  static List<TextoLectura> obtenerTextosLectura({
    NivelLectura? nivel,
    int? grupoEdad,
    TipoTexto? tipo,
  }) {
    List<TextoLectura> textos = _getTextosBase();

    if (nivel != null) {
      textos = textos.where((t) => t.nivel == nivel).toList();
    }

    if (grupoEdad != null) {
      textos = textos.where((t) => t.grupoEdad == grupoEdad).toList();
    }

    if (tipo != null) {
      textos = textos.where((t) => t.tipo == tipo).toList();
    }

    return textos;
  }

  // Evaluar la lectura del usuario
  static EvaluacionLectura evaluarLectura({
    required TextoLectura texto,
    required String audioTranscripcion,
    required int tiempoLectura,
  }) {
    final palabrasTexto = _extraerPalabras(texto.contenido);
    final palabrasLeidas = _extraerPalabras(audioTranscripcion);

    // Calcular precisión
    final precision = _calcularPrecision(palabrasTexto, palabrasLeidas);

    // Identificar errores
    final errores = _identificarErrores(palabrasTexto, palabrasLeidas);

    // Calcular velocidad de lectura
    final velocidadLectura = _calcularVelocidadLectura(
      palabrasTexto.length,
      tiempoLectura,
    );

    // Calcular fluidez general
    final fluidez = _calcularFluidez(precision, velocidadLectura, errores);

    return EvaluacionLectura(
      textoId: texto.id,
      velocidadLectura: velocidadLectura,
      precisionLectura: precision,
      palabrasIncorrectas: errores['incorrectas'] ?? [],
      palabrasOmitidas: errores['omitidas'] ?? [],
      tiempoLectura: tiempoLectura,
      fluidez: fluidez,
      fechaEvaluacion: DateTime.now(),
      detallesTecnicos: {
        'totalPalabrasTexto': palabrasTexto.length,
        'totalPalabrasLeidas': palabrasLeidas.length,
        'erroresTotales':
            (errores['incorrectas']?.length ?? 0) +
            (errores['omitidas']?.length ?? 0),
      },
    );
  }

  // Guardar progreso del juego
  static Future<Map<String, dynamic>?> saveProgress({
    required int puntos,
    required int textosCompletados,
    required NivelLectura nivel,
    required List<EvaluacionLectura> evaluaciones,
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

      // Calcular estadísticas de las evaluaciones
      final estadisticas = _calcularEstadisticasEvaluaciones(evaluaciones);

      final response = await http.post(
        Uri.parse('$_baseUrl/child-progress'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'childId': childId,
          'gameData': {
            'gameName': 'LecturaFeedback',
            'points': puntos,
            'levelsCompleted': textosCompletados,
            'highestDifficulty': _getDifficultyString(nivel),
            'lastPlayed': DateTime.now().toIso8601String(),
            'estadisticasLectura': estadisticas,
          },
          'totalPoints': puntos,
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

  // Obtener perfil del niño para ajustar dificultad
  static Future<Map<String, dynamic>?> getChildProfile() async {
    try {
      final userData = await AuthService.getUserData();
      final token = await AuthService.getToken();

      if (userData == null || token == null) {
        return null;
      }

      final childId =
          userData['id_niño'] ?? userData['childId'] ?? userData['_id'];
      if (childId == null) {
        return null;
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/child-profile/$childId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error al obtener perfil del niño: $e');
      return null;
    }
  }

  // Métodos privados para cálculos
  static List<String> _extraerPalabras(String texto) {
    return texto
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'))
        .where((palabra) => palabra.isNotEmpty)
        .toList();
  }

  static double _calcularPrecision(
    List<String> palabrasTexto,
    List<String> palabrasLeidas,
  ) {
    if (palabrasTexto.isEmpty) return 0.0;

    int correctas = 0;
    int minLength = min(palabrasTexto.length, palabrasLeidas.length);

    for (int i = 0; i < minLength; i++) {
      if (palabrasTexto[i] == palabrasLeidas[i]) {
        correctas++;
      }
    }

    return (correctas / palabrasTexto.length) * 100;
  }

  static Map<String, List<String>> _identificarErrores(
    List<String> palabrasTexto,
    List<String> palabrasLeidas,
  ) {
    List<String> incorrectas = [];
    List<String> omitidas = [];

    int maxLength = max(palabrasTexto.length, palabrasLeidas.length);

    for (int i = 0; i < maxLength; i++) {
      if (i >= palabrasTexto.length) {
        // Palabras extra leídas
        incorrectas.add(palabrasLeidas[i]);
      } else if (i >= palabrasLeidas.length) {
        // Palabras omitidas
        omitidas.add(palabrasTexto[i]);
      } else if (palabrasTexto[i] != palabrasLeidas[i]) {
        // Palabras incorrectas
        incorrectas.add(palabrasLeidas[i]);
        omitidas.add(palabrasTexto[i]);
      }
    }

    return {'incorrectas': incorrectas, 'omitidas': omitidas};
  }

  static double _calcularVelocidadLectura(
    int totalPalabras,
    int tiempoSegundos,
  ) {
    if (tiempoSegundos == 0) return 0.0;
    return (totalPalabras / tiempoSegundos) * 60; // palabras por minuto
  }

  static double _calcularFluidez(
    double precision,
    double velocidad,
    Map<String, List<String>> errores,
  ) {
    // Peso de la precisión: 60%
    // Peso de la velocidad: 30% (normalizada)
    // Peso de los errores: 10%

    final pesoPrecision = precision * 0.6;
    final pesoVelocidad =
        min(velocidad / 120, 1.0) * 30; // Normalizar a 120 ppm
    final pesoErrores = max(
      0,
      10 - (errores['incorrectas']!.length + errores['omitidas']!.length),
    );

    return pesoPrecision + pesoVelocidad + pesoErrores;
  }

  static Map<String, dynamic> _calcularEstadisticasEvaluaciones(
    List<EvaluacionLectura> evaluaciones,
  ) {
    if (evaluaciones.isEmpty) {
      return {
        'promedioFluidez': 0.0,
        'promedioVelocidad': 0.0,
        'promedioPrecision': 0.0,
        'totalEvaluaciones': 0,
      };
    }

    final promedioFluidez =
        evaluaciones.map((e) => e.fluidez).reduce((a, b) => a + b) /
        evaluaciones.length;
    final promedioVelocidad =
        evaluaciones.map((e) => e.velocidadLectura).reduce((a, b) => a + b) /
        evaluaciones.length;
    final promedioPrecision =
        evaluaciones.map((e) => e.precisionLectura).reduce((a, b) => a + b) /
        evaluaciones.length;

    return {
      'promedioFluidez': promedioFluidez,
      'promedioVelocidad': promedioVelocidad,
      'promedioPrecision': promedioPrecision,
      'totalEvaluaciones': evaluaciones.length,
      'mejorFluidez': evaluaciones.map((e) => e.fluidez).reduce(max),
      'peorFluidez': evaluaciones.map((e) => e.fluidez).reduce(min),
    };
  }

  static String _getDifficultyString(NivelLectura nivel) {
    switch (nivel) {
      case NivelLectura.facil:
        return 'fácil';
      case NivelLectura.medio:
        return 'medio';
      case NivelLectura.dificil:
        return 'difícil';
    }
  }

  // Textos base para el juego
  static List<TextoLectura> _getTextosBase() {
    return [
      // Nivel Fácil
      TextoLectura(
        id: 1,
        titulo: "El Gato y el Ratón",
        contenido:
            "El gato corre. El ratón huye. El gato es grande. El ratón es pequeño. El gato juega. El ratón come queso.",
        tipo: TipoTexto.cuento,
        nivel: NivelLectura.facil,
        grupoEdad: 1,
        imagen: "🐱",
        palabrasClave: ["gato", "ratón", "corre", "huye"],
        tiempoEstimadoLectura: 30,
        descripcion: "Una historia simple sobre un gato y un ratón",
      ),
      TextoLectura(
        id: 2,
        titulo: "La Casa Roja",
        contenido:
            "Mi casa es roja. Mi casa es grande. En mi casa hay una puerta. En mi casa hay ventanas. Me gusta mi casa.",
        tipo: TipoTexto.historia,
        nivel: NivelLectura.facil,
        grupoEdad: 1,
        imagen: "🏠",
        palabrasClave: ["casa", "roja", "puerta", "ventanas"],
        tiempoEstimadoLectura: 25,
        descripcion: "Descripción de una casa",
      ),

      // Nivel Medio
      TextoLectura(
        id: 3,
        titulo: "El Bosque Mágico",
        contenido:
            "En el bosque mágico viven muchos animales. Los pájaros cantan en las ramas altas. Los conejos saltan entre los arbustos. Los árboles son muy altos y verdes. El bosque es un lugar especial donde todos los animales son amigos.",
        tipo: TipoTexto.cuento,
        nivel: NivelLectura.medio,
        grupoEdad: 2,
        imagen: "🌲",
        palabrasClave: ["bosque", "animales", "pájaros", "árboles"],
        tiempoEstimadoLectura: 45,
        descripcion: "Una aventura en un bosque lleno de animales",
      ),
      TextoLectura(
        id: 4,
        titulo: "La Luna y las Estrellas",
        contenido:
            "Por la noche, la luna brilla en el cielo. Las estrellas parpadean como pequeñas luces. La luna es redonda y blanca. Las estrellas son pequeñas y brillantes. Juntas iluminan la noche oscura.",
        tipo: TipoTexto.poema,
        nivel: NivelLectura.medio,
        grupoEdad: 2,
        imagen: "🌙",
        palabrasClave: ["luna", "estrellas", "noche", "cielo"],
        tiempoEstimadoLectura: 40,
        descripcion: "Un poema sobre la noche y el cielo",
      ),

      // Nivel Difícil
      TextoLectura(
        id: 5,
        titulo: "La Aventura del Explorador",
        contenido:
            "Marco era un explorador valiente que viajaba por el mundo. Un día, decidió explorar una montaña misteriosa. Subió por senderos empinados y cruzó ríos turbulentos. En la cima, descubrió una cueva oculta llena de tesoros antiguos. Marco había encontrado la aventura de su vida.",
        tipo: TipoTexto.historia,
        nivel: NivelLectura.dificil,
        grupoEdad: 3,
        imagen: "🗻",
        palabrasClave: ["explorador", "aventura", "montaña", "tesoros"],
        tiempoEstimadoLectura: 60,
        descripcion: "Una emocionante aventura de exploración",
      ),
      TextoLectura(
        id: 6,
        titulo: "El Misterio del Castillo",
        contenido:
            "En un castillo antiguo, había un misterio que nadie podía resolver. Las puertas se abrían solas, las escaleras cambiaban de lugar, y se escuchaban ruidos extraños por la noche. Los habitantes del pueblo decían que el castillo estaba embrujado. Solo una niña valiente logró descubrir la verdad.",
        tipo: TipoTexto.cuento,
        nivel: NivelLectura.dificil,
        grupoEdad: 3,
        imagen: "🏰",
        palabrasClave: ["castillo", "misterio", "embrujado", "valiente"],
        tiempoEstimadoLectura: 75,
        descripcion: "Un misterio emocionante en un castillo",
      ),
    ];
  }
}
