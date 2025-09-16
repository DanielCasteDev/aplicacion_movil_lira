import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'src/features/auth/auth.dart';
import 'src/features/home/screens/home_screen.dart';
import 'src/core/theme/theme_provider.dart';
import 'src/core/services/auth_service.dart';
import 'src/core/services/connectivity_service.dart';
import 'src/core/services/offline_sync_service.dart';
import 'src/core/services/offline_auth_service.dart';
import 'src/core/services/notification_service.dart';
import 'src/core/screens/splash_screen.dart';
import 'src/core/widgets/connection_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => ConnectivityService()),
        ChangeNotifierProvider(create: (context) => OfflineSyncService()),
        ChangeNotifierProvider(create: (context) => OfflineAuthService()),
        ChangeNotifierProvider(create: (context) => NotificationService()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'LIRA',
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const AppSplashScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class AppSplashScreen extends StatefulWidget {
  const AppSplashScreen({super.key});

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen> {
  bool _showSplash = true;
  bool _servicesInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      // Inicializar servicios en paralelo
      await Future.wait([
        ConnectivityService().initialize(),
        OfflineSyncService().initialize(),
        OfflineAuthService().initialize(),
        NotificationService().initialize(),
      ]);

      setState(() {
        _servicesInitialized = true;
      });
    } catch (e) {
      debugPrint('Error inicializando servicios: $e');
      setState(() {
        _servicesInitialized = true; // Continuar aunque haya error
      });
    }
  }

  void _onSplashComplete() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash || !_servicesInitialized) {
      return SplashScreen(onAnimationComplete: _onSplashComplete);
    }

    return AuthWrapper();
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool? _isAuthenticated;
  bool _isCheckingAuth = true;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    if (_hasInitialized) return;

    try {
      final connectivityService = Provider.of<ConnectivityService>(
        context,
        listen: false,
      );
      final offlineAuthService = Provider.of<OfflineAuthService>(
        context,
        listen: false,
      );

      final authResult = await _checkAuthentication(
        connectivityService,
        offlineAuthService,
      );

      if (mounted) {
        setState(() {
          _isAuthenticated = authResult;
          _isCheckingAuth = false;
          _hasInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error en inicialización de auth: $e');
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
          _isCheckingAuth = false;
          _hasInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ConnectivityService, OfflineAuthService>(
      builder: (context, connectivityService, offlineAuthService, child) {
        // Si está verificando autenticación inicial
        if (_isCheckingAuth) {
          return _buildLoadingScreen(connectivityService);
        }

        // Si está offline y verificando conexión
        if (connectivityService.isOffline && !_hasInitialized) {
          return Stack(
            children: [
              _buildBaseScreen(),
              ConnectionOverlay(
                show: true,
                message: 'Sin conexión a internet',
                onRetry: () {
                  connectivityService.forceCheckConnection();
                  _initializeAuth();
                },
              ),
            ],
          );
        }

        // Pantalla final basada en autenticación
        if (_isAuthenticated == true) {
          return HomeScreen();
        } else {
          return LoginScreen();
        }
      },
    );
  }

  Widget _buildLoadingScreen(ConnectivityService connectivityService) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.orange.shade50,
              Colors.white,
              Colors.orange.shade50,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.orange.shade400,
                ),
              ),
              SizedBox(height: 20),
              Text(
                connectivityService.isOffline
                    ? 'Verificando acceso offline...'
                    : 'Verificando autenticación...',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBaseScreen() {
    return LoginScreen();
  }

  Future<bool> _checkAuthentication(
    ConnectivityService connectivityService,
    OfflineAuthService offlineAuthService,
  ) async {
    debugPrint('🔐 Iniciando verificación de autenticación...');
    debugPrint(
      '📡 Estado de conexión actual: ${connectivityService.isOnline ? "Online" : "Offline"}',
    );

    try {
      // Solo agregar delay si está offline
      if (connectivityService.isOffline) {
        debugPrint('⏳ Sin conexión detectada, agregando delay...');
        await Future.delayed(const Duration(milliseconds: 2000));
      } else {
        debugPrint('✅ Conexión detectada, verificación rápida');
      }

      // Si está offline, intentar login offline
      if (connectivityService.isOffline) {
        debugPrint('🔄 Intentando login offline...');
        return await offlineAuthService.attemptOfflineLogin();
      }

      // Si está online, verificar autenticación normal
      debugPrint('🌐 Verificando autenticación online...');
      return await AuthService.isAuthenticated();
    } catch (e) {
      debugPrint('❌ Error verificando autenticación: $e');
      return false;
    }
  }
}
