import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';

  ThemeMode _themeMode = ThemeMode.light;
  String _language = 'es';

  ThemeMode get themeMode => _themeMode;
  String get language => _language;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Constructor que inicializa las preferencias
  ThemeProvider() {
    _loadPreferences();
  }

  // Cargar preferencias guardadas
  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Cargar tema
      final themeString = prefs.getString(_themeKey);
      if (themeString != null) {
        _themeMode = ThemeMode.values.firstWhere(
          (mode) => mode.toString() == themeString,
          orElse: () => ThemeMode.light,
        );
      }

      // Cargar idioma
      final savedLanguage = prefs.getString(_languageKey);
      if (savedLanguage != null) {
        _language = savedLanguage;
      }

      notifyListeners();
    } catch (e) {
      print('Error cargando preferencias: $e');
    }
  }

  // Guardar preferencias
  Future<void> _savePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, _themeMode.toString());
      await prefs.setString(_languageKey, _language);
    } catch (e) {
      print('Error guardando preferencias: $e');
    }
  }

  // Tema claro
  ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primarySwatch: Colors.orange,
    primaryColor: Colors.orange.shade400,
    scaffoldBackgroundColor: Colors.grey.shade50,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.grey.shade800,
        fontSize: 20,
        fontWeight: FontWeight.w500,
      ),
      iconTheme: IconThemeData(color: Colors.grey.shade700),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.orange.shade400,
      brightness: Brightness.light,
    ),
  );

  // Tema oscuro
  ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primarySwatch: Colors.orange,
    primaryColor: Colors.orange.shade400,
    scaffoldBackgroundColor: Colors.grey.shade900,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w500,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: Colors.grey.shade800,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.orange.shade400,
      brightness: Brightness.dark,
    ),
  );

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    _savePreferences();
  }

  void setLanguage(String language) {
    _language = language;
    notifyListeners();
    _savePreferences();
  }

  // Obtener texto según idioma
  String getText(String key) {
    final texts = {
      'es': {
        'app_title': 'LIRA - Aprende a leer',
        'settings': 'Configuración',
        'games': 'Juegos Educativos',
        'dark_mode': 'Modo Oscuro',
        'language': 'Idioma',
        'notifications': 'Notificaciones',
        'sound_effects': 'Efectos de Sonido',
        'logout': 'Cerrar Sesión',
        'help': 'Ayuda',
        'version': 'Versión',
        'hello': '¡Hola pequeño lector! 👋',
        'ready_to_learn': 'LIRA está lista para jugar y aprender',
        'games_to_learn': 'Juegos para aprender 🎮',
        'today_achievements': 'Tus logros de hoy 🏆',
        'see_all': 'Ver todos',
        'play': 'Jugar',
        'coming_soon': '¡Próximamente disponible!',
        'understand': 'Entendido',
      },
      'en': {
        'app_title': 'LIRA - Learn to read',
        'settings': 'Settings',
        'games': 'Educational Games',
        'dark_mode': 'Dark Mode',
        'language': 'Language',
        'notifications': 'Notifications',
        'sound_effects': 'Sound Effects',
        'logout': 'Logout',
        'help': 'Help',
        'version': 'Version',
        'hello': 'Hello little reader! 👋',
        'ready_to_learn': 'LIRA is ready to play and learn',
        'games_to_learn': 'Games to learn 🎮',
        'today_achievements': 'Your achievements today 🏆',
        'see_all': 'See all',
        'play': 'Play',
        'coming_soon': 'Coming soon!',
        'understand': 'Got it',
      },
      'fr': {
        'app_title': 'LIRA - Apprendre à lire',
        'settings': 'Paramètres',
        'games': 'Jeux Éducatifs',
        'dark_mode': 'Mode Sombre',
        'language': 'Langue',
        'notifications': 'Notifications',
        'sound_effects': 'Effets Sonores',
        'logout': 'Déconnexion',
        'help': 'Aide',
        'version': 'Version',
        'hello': 'Bonjour petit lecteur ! 👋',
        'ready_to_learn': 'LIRA est prête à jouer et apprendre',
        'games_to_learn': 'Jeux pour apprendre 🎮',
        'today_achievements': 'Tes réussites aujourd\'hui 🏆',
        'see_all': 'Voir tout',
        'play': 'Jouer',
        'coming_soon': 'Bientôt disponible !',
        'understand': 'Compris',
      },
    };

    return texts[_language]?[key] ?? texts['es']?[key] ?? key;
  }
}
