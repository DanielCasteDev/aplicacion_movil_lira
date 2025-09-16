import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../vocales_game/vocales_game.dart';
import '../formar_palabras_game/screens/formar_palabras_game_screen.dart';
import '../completa_silaba_game/screens/completa_silaba_game_screen.dart';
import '../cuentos_divertidos_game/screens/cuentos_divertidos_game_screen.dart';
import '../lectura_feedback_game/screens/lectura_feedback_game_screen.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  _GamesScreenState createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Obtener información de la pantalla
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    // Calcular tamaños responsivos
    final double horizontalPadding = screenWidth * 0.06; // 6% del ancho
    final double verticalPadding = screenHeight * 0.02; // 2% de la altura
    final double cardHeight =
        screenHeight * 0.25; // 25% de la altura de pantalla
    final double iconSize = screenWidth * 0.06; // 6% del ancho para iconos
    final double titleFontSize =
        screenWidth * 0.07; // 7% del ancho para títulos
    final double subtitleFontSize =
        screenWidth * 0.04; // 4% del ancho para subtítulos
    final double buttonHeight =
        screenHeight * 0.06; // 6% de la altura para botones

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors:
                    themeProvider.isDarkMode
                        ? [
                          Colors.grey.shade900,
                          Colors.grey.shade800,
                          Colors.grey.shade900,
                        ]
                        : [
                          Colors.orange.shade50,
                          Colors.white,
                          Colors.orange.shade50,
                        ],
              ),
            ),
            child: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    // Header responsivo
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: verticalPadding,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              // Botón de regreso responsivo
                              Container(
                                width: screenWidth * 0.12,
                                height: screenWidth * 0.12,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(
                                        context,
                                      ).shadowColor.withValues(alpha: 0.1),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: Icon(
                                    Icons.arrow_back_ios,
                                    color: Theme.of(context).iconTheme.color,
                                    size: screenWidth * 0.05,
                                  ),
                                ),
                              ),
                              // Título centrado y responsivo
                              Expanded(
                                child: Text(
                                  themeProvider.getText('games'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: titleFontSize,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        Theme.of(
                                          context,
                                        ).textTheme.headlineLarge?.color,
                                  ),
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.12),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Text(
                            themeProvider.getText('games_to_learn'),
                            style: TextStyle(
                              fontSize: screenWidth * 0.042,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Contenido de juegos
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        child: Column(
                          children: [
                            // Primera fila de juegos
                            LayoutBuilder(
                              builder: (context, constraints) {
                                return Row(
                                  children: [
                                    Expanded(
                                      child: _buildGameCard(
                                        context: context,
                                        title: 'Letras y Sonidos',
                                        icon: Icons.music_note_rounded,
                                        color: Color(0xFFFF6B35),
                                        cardHeight: cardHeight,
                                        onTap:
                                            () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        VocalesGameScreen(),
                                              ),
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: screenWidth * 0.04),
                                    Expanded(
                                      child: _buildGameCard(
                                        context: context,
                                        title: 'Formar Palabras',
                                        icon: Icons.extension_rounded,
                                        color: Color(0xFFFF8E53),
                                        cardHeight: cardHeight,
                                        onTap:
                                            () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        FormarPalabrasGameScreen(),
                                              ),
                                            ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),

                            // Segunda fila de juegos
                            LayoutBuilder(
                              builder: (context, constraints) {
                                return Row(
                                  children: [
                                    Expanded(
                                      child: _buildGameCard(
                                        context: context,
                                        title: 'Completa la Sílaba',
                                        icon: Icons.text_fields,
                                        color: Color(0xFFFFA726),
                                        cardHeight: cardHeight,
                                        onTap:
                                            () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        CompletaSilabaGameScreen(),
                                              ),
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: screenWidth * 0.04),
                                    Expanded(
                                      child: _buildGameCard(
                                        context: context,
                                        title: 'Cuentos Divertidos',
                                        icon: Icons.auto_stories_rounded,
                                        color: Color(0xFFFF7043),
                                        cardHeight: cardHeight,
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) =>
                                                      const CuentosDivertidosGameScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: screenHeight * 0.02),

                            // Tercera fila de juegos
                            LayoutBuilder(
                              builder: (context, constraints) {
                                return Row(
                                  children: [
                                    Expanded(
                                      child: _buildGameCard(
                                        context: context,
                                        title: 'Lectura con Feedback',
                                        icon: Icons.record_voice_over,
                                        color: Color(0xFFFF5722),
                                        cardHeight: cardHeight,
                                        onTap:
                                            () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        LecturaFeedbackGameScreen(),
                                              ),
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: screenWidth * 0.04),
                                    Expanded(
                                      child: Container(
                                        height: cardHeight,
                                        decoration: BoxDecoration(
                                          color: Theme.of(
                                            context,
                                          ).cardColor.withValues(alpha: 0.5),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.withValues(
                                              alpha: 0.3,
                                            ),
                                            width: 2,
                                          ),
                                        ),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.add_circle_outline,
                                                size: screenWidth * 0.08,
                                                color: Colors.grey,
                                              ),
                                              SizedBox(
                                                height: screenWidth * 0.02,
                                              ),
                                              Text(
                                                'Próximamente',
                                                style: TextStyle(
                                                  fontSize: screenWidth * 0.032,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.grey,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: screenHeight * 0.04),

                            // Footer motivacional responsivo
                            Container(
                              padding: EdgeInsets.all(screenWidth * 0.06),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors:
                                      themeProvider.isDarkMode
                                          ? [
                                            Colors.grey.shade700,
                                            Colors.grey.shade800,
                                          ]
                                          : [
                                            Colors.orange.shade100,
                                            Colors.orange.shade50,
                                          ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.orange.shade200.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: screenWidth * 0.14,
                                    height: screenWidth * 0.14,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.orange.shade200
                                              .withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.emoji_events_rounded,
                                      color: Color(0xFFFF6B35),
                                      size: screenWidth * 0.07,
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.04),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '¡Sigue practicando!',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.045,
                                            fontWeight: FontWeight.w600,
                                            color:
                                                Theme.of(context)
                                                    .textTheme
                                                    .headlineMedium
                                                    ?.color,
                                          ),
                                        ),
                                        SizedBox(height: screenHeight * 0.005),
                                        Text(
                                          'Cada juego te ayuda a leer mejor',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.035,
                                            color:
                                                Theme.of(
                                                  context,
                                                ).textTheme.bodyMedium?.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.03),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGameCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required double cardHeight,
    required VoidCallback onTap,
  }) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;

    return AnimatedContainer(
      duration: Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
        border: Border.all(color: color.withValues(alpha: 0.18), width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: screenWidth * 0.13,
                height: screenWidth * 0.13,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: screenWidth * 0.07, color: color),
              ),
              SizedBox(height: screenWidth * 0.02),
              SizedBox(
                width: screenWidth * 0.3,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: screenWidth * 0.032,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(height: screenWidth * 0.008),
            ],
          ),
        ),
      ),
    );
  }

  void _showGameDialog(BuildContext context, String gameTitle) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.games_rounded,
                color: Color(0xFFFF6B35),
                size: screenWidth * 0.06,
              ),
              SizedBox(width: screenWidth * 0.02),
              Expanded(
                child: Text(
                  gameTitle,
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                themeProvider.getText('coming_soon'),
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              SizedBox(height: screenWidth * 0.02),
              Text(
                'Estamos trabajando en hacer este juego aún más divertido para ti.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                themeProvider.getText('understand'),
                style: TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.w600,
                  fontSize: screenWidth * 0.035,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
