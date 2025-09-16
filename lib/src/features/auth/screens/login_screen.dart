import 'package:flutter/material.dart';
import '../../home/screens/home_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/widgets/safe_text_field.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class _LoginConstants {
  static const Duration snackBarDuration = Duration(seconds: 2);
  static const String logoPath = 'lib/src/assets/images/lira.png';

  // Colores más vivos
  static const Color primaryOrange = Color(0xFFFF7300); // Naranja fuerte
  static const Color secondaryYellow = Color(0xFFFFD600); // Amarillo vibrante
  static const Color background = Color(0xFFFFF8F2);

  // Dimensiones
  static double buttonHeight(double screenHeight) => 56;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor:
            isError ? Colors.red.shade500 : _LoginConstants.primaryOrange,
        behavior: SnackBarBehavior.floating,
        duration: _LoginConstants.snackBarDuration,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterScreen()),
    );
  }

  void _navigateToForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ForgotPasswordScreen()),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final result = await AuthService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (result['success']) {
        final userData = result['user'];
        _showSnackBar('¡Bienvenido ${userData['nombre']}! 🎉', isError: false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else {
        _showSnackBar(result['message']);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error de conexión. Verifica tu internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: _LoginConstants.background,
      body: Stack(
        children: [
          // Gradiente superior con curva
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _TopCurveClipper(),
              child: Container(
                height: screenHeight * 0.36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _LoginConstants.primaryOrange,
                      _LoginConstants.secondaryYellow,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.08,
                vertical: screenHeight * 0.04,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Espacio arriba
                  SizedBox(height: screenHeight * 0.08),
                  // Título claro y subtítulo (antes estaba el logo)
                  Column(
                    children: [
                      Text(
                        '¡Bienvenido a LIRA!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth * 0.07,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Aprende, juega y crece con LIRA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth * 0.045,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  // Logo grande (antes estaban los textos)
                  Center(
                    child: Image.asset(
                      _LoginConstants.logoPath,
                      width: screenWidth * 0.32,
                      height: screenWidth * 0.32,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (context, error, stackTrace) => Icon(
                            Icons.school_rounded,
                            size: screenWidth * 0.18,
                            color: _LoginConstants.primaryOrange,
                          ),
                    ),
                  ),
                  // Espacio entre textos y formulario
                  SizedBox(height: screenHeight * 0.09),
                  // Formulario
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Campo correo
                        SafeTextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          labelText: 'Correo',
                          prefixIcon: Icons.email_outlined,
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            color: Colors.black87,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa tu correo';
                            }
                            if (!RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                            ).hasMatch(value)) {
                              return 'Por favor ingresa un correo válido';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 18),
                        // Campo contraseña
                        SafeTextFormField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          labelText: 'Contraseña',
                          prefixIcon: Icons.lock_outline,
                          suffixIcon:
                              _isPasswordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                          onSuffixIconPressed:
                              () => setState(
                                () => _isPasswordVisible = !_isPasswordVisible,
                              ),
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            color: Colors.black87,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingresa tu contraseña';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        // Olvidé mi contraseña
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _navigateToForgotPassword,
                            child: Text(
                              '¿Olvidaste tu contraseña?',
                              style: TextStyle(
                                color: _LoginConstants.primaryOrange,
                                fontWeight: FontWeight.w600,
                                fontSize: screenWidth * 0.037,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 28),
                        // Botones grandes y claros
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: _LoginConstants.buttonHeight(
                                  screenHeight,
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        _LoginConstants.primaryOrange,
                                        _LoginConstants.secondaryYellow,
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _LoginConstants.primaryOrange
                                            .withOpacity(0.25),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed: _isLoading ? null : _login,
                                    icon: Icon(
                                      Icons.login,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    label:
                                        _isLoading
                                            ? SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                            )
                                            : Text(
                                              'Iniciar Sesión',
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      elevation: 0,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 0,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: SizedBox(
                                height: _LoginConstants.buttonHeight(
                                  screenHeight,
                                ),
                                child: OutlinedButton.icon(
                                  onPressed: _navigateToRegister,
                                  icon: Icon(
                                    Icons.person_add_alt_1,
                                    color: _LoginConstants.primaryOrange,
                                    size: 22,
                                  ),
                                  label: Text(
                                    'Registrarse',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        _LoginConstants.primaryOrange,
                                    side: BorderSide(
                                      color: _LoginConstants.primaryOrange,
                                      width: 2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Espacio después del formulario
                  SizedBox(height: screenHeight * 0.08),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Clipper para la curva superior
class _TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.85);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height * 0.85,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
