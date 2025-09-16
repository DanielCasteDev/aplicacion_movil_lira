import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/silaba_challenge.dart';
import '../services/completa_silaba_service.dart';

class CompletaSilabaGameScreen extends StatefulWidget {
  const CompletaSilabaGameScreen({Key? key}) : super(key: key);

  @override
  State<CompletaSilabaGameScreen> createState() =>
      _CompletaSilabaGameScreenState();
}

class _CompletaSilabaGameScreenState extends State<CompletaSilabaGameScreen> {
  int? dificultad; // 1: fácil, 2: medio, 3: difícil
  int currentLevel = 0;
  int points = 0;
  bool showDifficultySelection = true;
  bool completed = false;
  bool showSuccess = false;
  bool savingProgress = false;
  String? saveMessage;
  bool gameOver = false;

  List<SilabaChallenge> challenges = [];
  Random random = Random();
  FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initializeTTS();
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

  void startGame() {
    setState(() {
      currentLevel = 0;
      points = 0;
      completed = false;
      showSuccess = false;
      gameOver = false;
      showDifficultySelection = false;
      challenges =
          dificultad != null
              ? List<SilabaChallenge>.from(
                SilabaChallenge.getByDificultad(dificultad!),
              )
              : [];
      challenges.shuffle();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      _speakCurrentWord();
    });
  }

  SilabaChallenge? getCurrentChallenge() {
    if (challenges.isEmpty) return null;
    return challenges[currentLevel % challenges.length];
  }

  void _speakCurrentWord() async {
    final challenge = getCurrentChallenge();
    if (challenge != null) {
      await flutterTts.stop();
      await flutterTts.speak(challenge.palabraCompleta);
    }
  }

  void checkAnswer(String selected) async {
    final challenge = getCurrentChallenge();
    if (challenge == null) return;
    setState(() {
      completed = true;
      showSuccess = selected == challenge.silabaCorrecta;
      if (showSuccess) points += 50;
    });
    if (showSuccess) {
      await flutterTts.stop();
      await flutterTts.speak(challenge.palabraCompleta);
    }
    Future.delayed(const Duration(seconds: 1), () async {
      if (!mounted) return;
      setState(() {
        completed = false;
        showSuccess = false;
        if (selected == challenge.silabaCorrecta) {
          currentLevel++;
          if (currentLevel >= challenges.length) {
            gameOver = true;
          }
        }
      });
      if (!gameOver) {
        _speakCurrentWord();
      } else {
        await saveProgress(points, currentLevel);
      }
    });
  }

  Future<void> saveProgress(int points, int levelsCompleted) async {
    setState(() {
      savingProgress = true;
      saveMessage = null;
    });
    final result = await CompletaSilabaService.saveProgress(
      points: points,
      levelsCompleted: levelsCompleted,
      dificultad: dificultad!,
    );
    setState(() {
      savingProgress = false;
      saveMessage =
          result != null
              ? '¡Progreso guardado!'
              : 'No se pudo guardar el progreso';
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        saveMessage = null;
      });
    });
  }

  void seleccionarDificultad(int nivel) {
    setState(() {
      dificultad = nivel;
      showDifficultySelection = false;
    });
    startGame();
  }

  void reiniciarJuego() {
    setState(() {
      currentLevel = 0;
      points = 0;
      completed = false;
      showSuccess = false;
      gameOver = false;
    });
    startGame();
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    if (showDifficultySelection) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Completa la Sílaba',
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
                      Icons.text_fields,
                      size: screenWidth * 0.15,
                      color: Color(0xFFFF6B35),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'Elige tu nivel de dificultad',
                      style: TextStyle(
                        fontSize: screenWidth * 0.055,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D3748),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      'Completa las sílabas faltantes',
                      style: TextStyle(
                        fontSize: screenWidth * 0.035,
                        color: Color(0xFF718096),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.04),
              // Opciones de dificultad
              _buildNivelCard(
                'Fácil',
                'Palabras sencillas',
                1,
                Color(0xFFFF6B35),
                screenWidth,
                screenHeight,
              ),
              SizedBox(height: screenHeight * 0.02),
              _buildNivelCard(
                'Medio',
                'Palabras intermedias',
                2,
                Color(0xFFFF8E53),
                screenWidth,
                screenHeight,
              ),
              SizedBox(height: screenHeight * 0.02),
              _buildNivelCard(
                'Difícil',
                'Palabras difíciles',
                3,
                Color(0xFFFFA726),
                screenWidth,
                screenHeight,
              ),
            ],
          ),
        ),
      );
    }

    final challenge = getCurrentChallenge();
    if (challenge == null || challenges.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.blue, size: 64),
              SizedBox(height: 16),
              Text(
                '¡Pronto disponible!',
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'No hay desafíos para este nivel todavía.',
                style: TextStyle(fontSize: 18, color: Colors.blue.shade700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed:
                    () => setState(() {
                      showDifficultySelection = true;
                    }),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade400,
                ),
                child: Text('Elegir otra dificultad'),
              ),
            ],
          ),
        ),
      );
    }

    if (gameOver) {
      Future.microtask(() => _showGameOverDialog(context));
      return Scaffold(body: Container(color: Colors.orange.shade100));
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: Colors.orange.shade100,
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed:
                              () => setState(() {
                                showDifficultySelection = true;
                              }),
                          icon: Icon(
                            Icons.arrow_back_ios,
                            size: screenWidth * 0.06,
                            color: Colors.deepOrange.shade400,
                          ),
                        ),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Puntos: ⭐ $points | Nivel: ${_getDifficultyName(dificultad!)}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                fontWeight: FontWeight.w700,
                                color: Colors.deepOrange.shade400,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.06),
                      ],
                    ),
                  ),
                  Text(
                    'Completa la palabra:',
                    style: TextStyle(
                      fontSize: screenWidth * 0.06,
                      fontWeight: FontWeight.w700,
                      color: Colors.deepOrange.shade400,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  // Palabra incompleta y botón de escuchar
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                    ),
                    child: Card(
                      color: Colors.orange.shade300, // Color sólido
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  challenge.palabraIncompleta,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.08,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 4,
                                        color: Colors.deepOrange.shade400,
                                        offset: Offset(2, 2),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.03),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(30),
                                onTap: completed ? null : _speakCurrentWord,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color:
                                        completed
                                            ? Colors.grey.shade300
                                            : Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: EdgeInsets.all(screenWidth * 0.02),
                                  child: Icon(
                                    Icons.volume_up,
                                    color:
                                        completed
                                            ? Colors.grey
                                            : Colors.deepOrange.shade700,
                                    size: screenWidth * 0.06,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  // Opciones de sílaba
                  if (!completed)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: screenWidth * 0.03,
                        runSpacing: screenHeight * 0.02,
                        children:
                            challenge.opciones.map((opcion) {
                              return Container(
                                constraints: BoxConstraints(
                                  maxWidth: screenWidth * 0.4,
                                  minWidth: screenWidth * 0.25,
                                ),
                                child: ElevatedButton(
                                  onPressed: () => checkAnswer(opcion),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange.shade300,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.04,
                                      vertical: screenHeight * 0.025,
                                    ),
                                    textStyle: TextStyle(
                                      fontSize: screenWidth * 0.06,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    elevation: 6,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      opcion,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  if (completed)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.03,
                      ),
                      child: Icon(
                        showSuccess ? Icons.check_circle : Icons.cancel,
                        color: showSuccess ? Colors.green : Colors.red,
                        size: screenWidth * 0.18,
                      ),
                    ),
                  if (completed)
                    Text(
                      showSuccess
                          ? '¡Correcto!'
                          : 'Incorrecto. La respuesta era: ${challenge.palabraCompleta}',
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        color: showSuccess ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  SizedBox(height: screenHeight * 0.04),
                  if (saveMessage != null)
                    Text(
                      saveMessage!,
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (savingProgress)
            Container(
              color: Colors.black.withOpacity(0.2),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  String _getDifficultyName(int nivel) {
    switch (nivel) {
      case 1:
        return 'Fácil';
      case 2:
        return 'Medio';
      case 3:
        return 'Difícil';
      default:
        return '';
    }
  }

  Widget _buildNivelCard(
    String titulo,
    String descripcion,
    int nivel,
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
        onTap: () => seleccionarDificultad(nivel),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Row(
            children: [
              Container(
                width: screenWidth * 0.12,
                height: screenWidth * 0.12,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.book, color: color, size: screenWidth * 0.06),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w600,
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
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: color,
                size: screenWidth * 0.04,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGameOverDialog(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final Size screenSize = MediaQuery.of(context).size;
        final double screenWidth = screenSize.width;
        final double screenHeight = screenSize.height;
        return Dialog(
          backgroundColor: Colors.orange.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.04,
              horizontal: screenWidth * 0.08,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.deepOrange.shade400,
                  size: screenWidth * 0.18,
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  '¡Datos guardados!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.07,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange.shade400,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  'Puntaje final: $points',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    color: Colors.deepOrange.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.03),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade300,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, screenHeight * 0.06),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(Icons.replay),
                  label: Text(
                    'Jugar de nuevo',
                    style: TextStyle(fontSize: screenWidth * 0.045),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    reiniciarJuego();
                  },
                ),
                SizedBox(height: screenHeight * 0.015),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange.shade300,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, screenHeight * 0.06),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(Icons.category),
                  label: Text(
                    'Cambiar dificultad',
                    style: TextStyle(fontSize: screenWidth * 0.045),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      showDifficultySelection = true;
                    });
                  },
                ),
                SizedBox(height: screenHeight * 0.015),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.deepOrange.shade400,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).maybePop();
                  },
                  child: Text(
                    'Salir',
                    style: TextStyle(fontSize: screenWidth * 0.045),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
