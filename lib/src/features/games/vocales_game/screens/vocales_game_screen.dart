import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/item_vocal.dart';
import '../services/vocales_service.dart';
import 'package:confetti/confetti.dart';

class VocalesGameScreen extends StatefulWidget {
  const VocalesGameScreen({super.key});

  @override
  _VocalesGameScreenState createState() => _VocalesGameScreenState();
}

class _VocalesGameScreenState extends State<VocalesGameScreen>
    with TickerProviderStateMixin {
  // Controladores de animación
  late AnimationController _animationController;
  late AnimationController _feedbackController;
  late AnimationController _celebrationController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _celebrationAnimation;

  // Variables del juego - EXACTAMENTE como en React
  ItemVocal? itemActual;
  List<String> opciones = [];
  String? respuestaSeleccionada;
  int puntos = 0;
  bool mostrarFeedback = false;
  bool juegoTerminado = false;
  int contadorPreguntas = 0;
  NivelDificultad? dificultad;
  List<String> itemsUsados = [];
  bool savingProgress = false;
  bool mostrarSeleccionDificultad = true;

  // Text-to-Speech
  FlutterTts flutterTts = FlutterTts();
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeTTS();
    _confettiController = ConfettiController(duration: Duration(seconds: 1));

    // Inicializar directamente sin cargar perfil
    setState(() {
      mostrarSeleccionDificultad = true;
      dificultad = null;
    });
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _feedbackController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _celebrationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _celebrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  void _initializeTTS() async {
    try {
      await flutterTts.setLanguage('es-ES');
      await flutterTts.setPitch(1.0);
      await flutterTts.setSpeechRate(0.5);
    } catch (e) {
      print('Error inicializando TTS: $e');
    }
  }

  void _hablarNombre(String nombre) async {
    try {
      await flutterTts.speak(nombre);
    } catch (e) {
      print('Error reproduciendo TTS: $e');
    }
  }

  // Función iniciarPregunta - EXACTAMENTE como en React
  void _iniciarPregunta() {
    if (dificultad == null) return;

    final preguntasPorNivel = ItemsVocales.preguntasPorNivel[dificultad!]!;

    if (contadorPreguntas >= preguntasPorNivel) {
      setState(() {
        juegoTerminado = true;
      });
      _saveProgress();
      return;
    }

    final itemsDisponibles =
        ItemsVocales.getItemsPorDificultad(
          dificultad!,
        ).where((item) => !itemsUsados.contains(item.nombre)).toList();

    if (itemsDisponibles.isEmpty) {
      setState(() {
        itemsUsados.clear();
      });
      return _iniciarPregunta();
    }

    final random = Random();
    final itemAleatorio =
        itemsDisponibles[random.nextInt(itemsDisponibles.length)];

    setState(() {
      itemActual = itemAleatorio;
      itemsUsados.add(itemAleatorio.nombre);
      respuestaSeleccionada = null;
      mostrarFeedback = false;
      contadorPreguntas++;
    });

    _hablarNombre(itemAleatorio.nombre);
    _generarOpciones(itemAleatorio);
    _animationController.reset();
    _animationController.forward();
  }

  // Función generarOpciones - EXACTAMENTE como en React
  void _generarOpciones(ItemVocal item) {
    final vocalesDisponibles = ItemsVocales.getVocalesDisponibles(dificultad!);
    final vocalesIncorrectas =
        vocalesDisponibles.where((v) => v != item.vocal).toList();

    final random = Random();
    final opcionesMezcladas = <String>[
      item.vocal,
      vocalesIncorrectas[random.nextInt(vocalesIncorrectas.length)],
      vocalesIncorrectas[random.nextInt(vocalesIncorrectas.length)],
      vocalesIncorrectas[random.nextInt(vocalesIncorrectas.length)],
    ]..shuffle();

    setState(() {
      opciones = opcionesMezcladas;
    });
  }

  // Función verificarRespuesta - EXACTAMENTE como en React
  void _verificarRespuesta(String vocal) {
    if (itemActual == null || mostrarFeedback || dificultad == null) return;

    setState(() {
      respuestaSeleccionada = vocal;
      mostrarFeedback = true;
    });

    _feedbackController.forward();

    if (vocal == itemActual!.vocal) {
      final nuevosPuntos = puntos + (itemActual!.dificultadNumerica * 20);
      setState(() {
        puntos = nuevosPuntos;
      });
      _celebrationController.forward();
      _confettiController.play();
      _saveProgress();
    }

    Future.delayed(Duration(milliseconds: 1500), () {
      _feedbackController.reset();
      _celebrationController.reset();
      _confettiController.stop();
      _iniciarPregunta();
    });
  }

  void _saveProgress() async {
    if (dificultad == null) return;

    setState(() {
      savingProgress = true;
    });

    try {
      final result = await VocalesService.saveProgress(
        points: puntos,
        levelsCompleted: contadorPreguntas,
        dificultad: dificultad!,
      );

      if (result != null) {
        print('Progreso guardado exitosamente');
      } else {
        print('No se pudo guardar el progreso, pero el juego continúa');
      }
    } catch (e) {
      print('Error al guardar progreso: $e');
    } finally {
      setState(() {
        savingProgress = false;
      });
    }
  }

  // Función seleccionarDificultad - EXACTAMENTE como en React
  void _seleccionarDificultad(NivelDificultad nivel) {
    setState(() {
      dificultad = nivel;
      mostrarSeleccionDificultad = false;
      puntos = 0;
      contadorPreguntas = 0;
      itemsUsados.clear();
    });

    // Iniciar el juego inmediatamente después de seleccionar dificultad
    Future.delayed(Duration(milliseconds: 100), () {
      _iniciarPregunta();
    });
  }

  void _reiniciarJuego() {
    setState(() {
      puntos = 0;
      contadorPreguntas = 0;
      juegoTerminado = false;
      itemsUsados.clear();
    });
    _iniciarPregunta();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _feedbackController.dispose();
    _celebrationController.dispose();
    _confettiController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    if (mostrarSeleccionDificultad) {
      return _buildDifficultySelectionScreen(screenWidth, screenHeight);
    }

    return _buildGameScreen(screenWidth, screenHeight);
  }

  Widget _buildDifficultySelectionScreen(
    double screenWidth,
    double screenHeight,
  ) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Letras y Sonidos',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontSize: screenWidth * 0.045,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.06),
        child: Column(
          children: [
            // Información del juego
            Container(
              padding: EdgeInsets.all(screenWidth * 0.06),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFF6B35).withValues(alpha: 0.08),
                    Color(0xFFFF8E53).withValues(alpha: 0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Color(0xFFFF6B35).withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.music_note_rounded,
                    size: screenWidth * 0.15,
                    color: Color(0xFFFF6B35),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Selecciona la Dificultad',
                    style: TextStyle(
                      fontSize: screenWidth * 0.055,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3748),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.04),

            // Opciones de dificultad - EXACTAMENTE como en React
            _buildNivelCard(
              '🐻',
              'Fácil',
              'Vocales básicas y palabras cortas',
              NivelDificultad.facil,
              Color(0xFF4CAF50),
              screenWidth,
              screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildNivelCard(
              '🦄',
              'Medio',
              'Incluye la U y palabras más largas',
              NivelDificultad.medio,
              Color(0xFFFF9800),
              screenWidth,
              screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildNivelCard(
              '🏛️',
              'Difícil',
              'Palabras complejas y menos comunes',
              NivelDificultad.dificil,
              Color(0xFFF44336),
              screenWidth,
              screenHeight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameScreen(double screenWidth, double screenHeight) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Letras y Sonidos',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontSize: screenWidth * 0.045,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (puntos > 0)
            Container(
              margin: EdgeInsets.only(right: 16),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Color(0xFFFF6B35).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Color(0xFFFF6B35).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: Color(0xFFFF6B35), size: 16),
                  SizedBox(width: 4),
                  Text(
                    '⭐ $puntos | Nivel: ${_getDifficultyName(dificultad!)}',
                    style: TextStyle(
                      color: Color(0xFFFF6B35),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                Color(0xFFFF6B35),
                Color(0xFFFF8E53),
                Color(0xFFFFA726),
                Color(0xFFFF7043),
              ],
              emissionFrequency: 0.15,
              numberOfParticles: 20,
              maxBlastForce: 20,
              minBlastForce: 8,
              gravity: 0.25,
            ),
          ),
          // Contenido principal del juego
          SingleChildScrollView(
            padding: EdgeInsets.all(screenWidth * 0.06),
            child: Column(
              children: [
                // Título del juego
                Text(
                  '¿Con qué vocal empieza?',
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF6B35),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.03),

                // Área del juego
                if (itemActual != null)
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: _buildGameContent(screenWidth, screenHeight),
                    ),
                  ),
              ],
            ),
          ),

          // Overlay para celebración
          if (mostrarFeedback && respuestaSeleccionada == itemActual?.vocal)
            _buildCelebrationOverlay(screenWidth, screenHeight),

          // Overlay para progreso guardado
          if (savingProgress) _buildSavingOverlay(screenWidth, screenHeight),

          // Overlay para juego terminado
          if (juegoTerminado) _buildGameOverOverlay(screenWidth, screenHeight),
        ],
      ),
    );
  }

  Widget _buildGameContent(double screenWidth, double screenHeight) {
    if (itemActual == null) return Container();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.06),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade200.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.orange.shade200, width: 4),
      ),
      child: Column(
        children: [
          // Imagen/emoji del item
          GestureDetector(
            onTap: () => _hablarNombre(itemActual!.nombre),
            child: Text(
              itemActual!.imagen,
              style: TextStyle(fontSize: screenWidth * 0.2),
            ),
          ),
          SizedBox(height: screenHeight * 0.02),

          // Mostrar nombre solo en dificultad difícil
          if (dificultad == NivelDificultad.dificil)
            Text(
              itemActual!.nombre,
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),

          SizedBox(height: screenHeight * 0.03),

          // Opciones de respuesta
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: screenWidth * 0.03,
            mainAxisSpacing: screenHeight * 0.02,
            childAspectRatio: 1.2,
            children:
                opciones.map((vocal) {
                  final isSelected = respuestaSeleccionada == vocal;
                  final isCorrect = vocal == itemActual!.vocal;

                  Color backgroundColor;
                  if (isSelected && mostrarFeedback) {
                    backgroundColor =
                        isCorrect ? Colors.green.shade400 : Colors.red.shade400;
                  } else {
                    backgroundColor = Colors.orange.shade100;
                  }

                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.orange.shade200,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.shade200.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap:
                            mostrarFeedback
                                ? null
                                : () => _verificarRespuesta(vocal),
                        child: Center(
                          child: Text(
                            vocal,
                            style: TextStyle(
                              fontSize: screenWidth * 0.1,
                              fontWeight: FontWeight.w700,
                              color:
                                  isSelected && mostrarFeedback
                                      ? Colors.white
                                      : Colors.orange.shade600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),

          // Feedback
          if (mostrarFeedback)
            AnimatedBuilder(
              animation: _feedbackController,
              builder: (context, child) {
                return Opacity(
                  opacity: _feedbackController.value,
                  child: Container(
                    margin: EdgeInsets.only(top: screenHeight * 0.02),
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      respuestaSeleccionada == itemActual!.vocal
                          ? '¡Correcto! +${itemActual!.dificultadNumerica * 20} puntos'
                          : 'Empieza con: ${itemActual!.vocal}',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w600,
                        color:
                            respuestaSeleccionada == itemActual!.vocal
                                ? Colors.green.shade600
                                : Colors.red.shade500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCelebrationOverlay(double screenWidth, double screenHeight) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _celebrationAnimation,
          builder: (context, child) {
            return Stack(
              children: List.generate(15, (index) {
                final random = Random();
                return Positioned(
                  left: random.nextDouble() * screenWidth,
                  top: random.nextDouble() * screenHeight,
                  child: Transform.scale(
                    scale: _celebrationAnimation.value,
                    child: Transform.rotate(
                      angle: _celebrationAnimation.value * 2 * pi,
                      child: Text(
                        ['✨', '🌟', '⭐', '🎉'][random.nextInt(4)],
                        style: TextStyle(fontSize: screenWidth * 0.08),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSavingOverlay(double screenWidth, double screenHeight) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: Container(
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.orange.shade400,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Guardando progreso...',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(double screenWidth, double screenHeight) {
    final maxPuntos =
        ItemsVocales.preguntasPorNivel[dificultad!]! *
        itemActual!.dificultadNumerica *
        20;
    final porcentaje = (puntos / maxPuntos * 100).round();

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Container(
            width: screenWidth * 0.9,
            padding: EdgeInsets.all(screenWidth * 0.06),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.shade200, width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '¡Juego Completado!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade600,
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text('🏆', style: TextStyle(fontSize: screenWidth * 0.15)),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  'Puntuación: $puntos puntos',
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  porcentaje >= 80
                      ? '¡Eres un experto en vocales!'
                      : '¡Sigue practicando!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Botones
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _reiniciarJuego,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade400,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Jugar otra vez',
                          style: TextStyle(
                            fontSize: screenWidth * 0.04,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            mostrarSeleccionDificultad = true;
                            juegoTerminado = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade300,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cambiar dificultad',
                          style: TextStyle(
                            fontSize: screenWidth * 0.04,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade200,
                          foregroundColor: Colors.orange.shade700,
                          padding: EdgeInsets.symmetric(
                            vertical: screenHeight * 0.015,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Volver al inicio',
                          style: TextStyle(
                            fontSize: screenWidth * 0.04,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNivelCard(
    String emoji,
    String titulo,
    String descripcion,
    NivelDificultad nivel,
    Color color,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _seleccionarDificultad(nivel),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            children: [
              Text(emoji, style: TextStyle(fontSize: screenWidth * 0.08)),
              SizedBox(height: screenHeight * 0.01),
              Text(
                titulo,
                style: TextStyle(
                  fontSize: screenWidth * 0.055,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              SizedBox(height: screenHeight * 0.005),
              Text(
                descripcion,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: Color(0xFF718096),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDifficultyName(NivelDificultad dificultad) {
    switch (dificultad) {
      case NivelDificultad.facil:
        return 'Fácil';
      case NivelDificultad.medio:
        return 'Medio';
      case NivelDificultad.dificil:
        return 'Difícil';
    }
  }
}
