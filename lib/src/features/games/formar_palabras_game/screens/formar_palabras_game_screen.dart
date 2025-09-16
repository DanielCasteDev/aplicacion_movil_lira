import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/word_challenge.dart';
import '../widgets/celebration_particles.dart';
import '../services/formar_palabras_service.dart';

class FormarPalabrasGameScreen extends StatefulWidget {
  const FormarPalabrasGameScreen({super.key});

  @override
  _FormarPalabrasGameScreenState createState() =>
      _FormarPalabrasGameScreenState();
}

class _FormarPalabrasGameScreenState extends State<FormarPalabrasGameScreen>
    with TickerProviderStateMixin {
  Dificultad? dificultad;
  int currentLevel = 0;
  List<String> letters = [];
  List<String> selectedLetters = [];
  bool completed = false;
  bool showHint = false;
  int points = 0;
  bool showSuccess = false;
  bool showConfetti = false;
  int timeLeft = 60;
  bool gameOver = false;
  bool gameCompleted = false;
  bool gameStarted = false;
  int? childAge;
  bool loadingProfile = false;
  Timer? timer;
  bool showDifficultySelection = true;
  bool savingProgress = false;
  String? saveMessage;

  @override
  void initState() {
    super.initState();
    // Aquí podrías cargar el perfil y edad si lo deseas
    // Simulación de edad para demo
    Future.delayed(Duration(milliseconds: 300), () {
      setState(() {
        childAge = 7; // Simula edad para recomendación
        loadingProfile = false;
      });
    });
  }

  void startGame() {
    // Cancelar cualquier temporizador existente
    timer?.cancel();

    setState(() {
      dificultad ??= Dificultad.facil; // Asegura que siempre haya dificultad
      gameStarted = true;
      currentLevel = 0;
      points = 0;
      timeLeft = 60;
      showHint = false;
      completed = false;
      showSuccess = false;
      showConfetti = false;
      gameOver = false;
      gameCompleted = false;
      selectedLetters = [];
      letters = [];
      showDifficultySelection = false;
    });

    initializeLevel();

    // Iniciar el temporizador
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() {
          if (timeLeft > 0) {
            timeLeft--;
          } else {
            gameOver = true;
            t.cancel();
          }
        });
      } else {
        t.cancel();
      }
    });
  }

  void initializeLevel() {
    final challenge = getCurrentChallenge();
    if (challenge == null) {
      setState(() {
        letters = [];
        selectedLetters = [];
        completed = false;
        showHint = false;
        showSuccess = false;
        showConfetti = false;
      });
      return;
    }
    final shuffled = List<String>.from(challenge.letters)..shuffle();
    setState(() {
      letters = shuffled;
      selectedLetters = [];
      completed = false;
      showHint = false;
      showSuccess = false;
      showConfetti = false;
    });
    print(
      'Nivel inicializado: ${currentLevel + 1}, Palabra: ${challenge.word}',
    );
  }

  WordChallenge? getCurrentChallenge() {
    final challenges = WordChallenges.getByDificultad(
      dificultad ?? Dificultad.facil,
    );
    if (challenges.isEmpty) return null;
    return challenges[currentLevel % challenges.length];
  }

  void handleLetterTap(int index) {
    setState(() {
      selectedLetters.add(letters[index]);
      letters.removeAt(index);
    });
    checkCompletion();
  }

  void handleSelectedLetterTap(int index) {
    setState(() {
      letters.add(selectedLetters[index]);
      selectedLetters.removeAt(index);
    });
  }

  void checkCompletion() async {
    final challenge = getCurrentChallenge();
    if (challenge == null) return;
    if (selectedLetters.join() == challenge.word) {
      setState(() {
        completed = true;
        showConfetti = true;
        points += 50;
      });
      await saveProgress(points, currentLevel + 1);
      Future.delayed(Duration(seconds: 2), () {
        setState(() {
          showSuccess = true;
          showConfetti = false;
        });
        // Avanzar automáticamente al siguiente nivel después de 3 segundos
        Future.delayed(Duration(seconds: 1), () {
          nextLevel();
        });
      });
    }
  }

  void nextLevel() {
    final challenges = WordChallenges.getByDificultad(
      dificultad ?? Dificultad.facil,
    );

    // Verificar si hemos completado todos los niveles
    if (currentLevel + 1 >= challenges.length) {
      // Juego completado
      setState(() {
        gameCompleted = true;
      });
      _showGameCompletedDialog();
      return;
    }

    // Cancelar el temporizador actual antes de reiniciarlo
    timer?.cancel();

    setState(() {
      currentLevel++;
      showSuccess = false;
      showConfetti = false;
      completed = false;
      selectedLetters = [];
      timeLeft = 60;
    });

    initializeLevel();

    // Reiniciar el temporizador para el nuevo nivel
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {
        if (timeLeft > 0) {
          timeLeft--;
        } else {
          gameOver = true;
          t.cancel();
        }
      });
    });
  }

  void showHintAction() {
    setState(() {
      showHint = true;
      points = max(0, points - 20);
    });
  }

  void seleccionarDificultad(Dificultad nivel) {
    setState(() {
      dificultad = nivel;
      showDifficultySelection = false;
    });
    startGame();
  }

  Future<void> saveProgress(int points, int levelsCompleted) async {
    setState(() {
      savingProgress = true;
      saveMessage = null;
    });
    final result = await FormarPalabrasService.saveProgress(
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
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        saveMessage = null;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    if (loadingProfile) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (showDifficultySelection) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Formar Palabras',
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
                      Icons.extension_rounded,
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
                      'Forma palabras con las letras disponibles',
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
                'Palabras de 3 letras',
                Dificultad.facil,
                Color(0xFFFF6B35),
                screenWidth,
                screenHeight,
              ),
              SizedBox(height: screenHeight * 0.02),
              _buildNivelCard(
                'Medio',
                'Palabras de 4-5 letras',
                Dificultad.medio,
                Color(0xFFFF8E53),
                screenWidth,
                screenHeight,
              ),
              SizedBox(height: screenHeight * 0.02),
              _buildNivelCard(
                'Difícil',
                'Palabras largas',
                Dificultad.dificil,
                Color(0xFFFFA726),
                screenWidth,
                screenHeight,
              ),
              // Recomendación basada en edad
              if (childAge != null)
                Padding(
                  padding: EdgeInsets.only(top: screenHeight * 0.04),
                  child: ElevatedButton(
                    onPressed:
                        () => seleccionarDificultad(
                          childAge! < 6
                              ? Dificultad.facil
                              : childAge! < 9
                              ? Dificultad.medio
                              : Dificultad.dificil,
                        ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade400,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      'Te recomendamos: ${childAge! < 6
                          ? 'Fácil'
                          : childAge! < 9
                          ? 'Medio'
                          : 'Difícil'}',
                      style: TextStyle(
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Pantalla de juego
    final challenge = getCurrentChallenge();
    if (challenge == null || letters.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 64),
              SizedBox(height: 16),
              Text(
                'No hay letras o reto para este nivel.',
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Intenta reiniciar el juego o elige otra dificultad.',
                style: TextStyle(fontSize: 18, color: Colors.orange.shade700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed:
                    () => setState(() {
                      showDifficultySelection = true;
                      gameStarted = false;
                    }),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade400,
                ),
                child: Text('Elegir otra dificultad'),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.amber.shade50, Colors.orange.shade100],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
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
                                  gameStarted = false;
                                }),
                            icon: Icon(
                              Icons.arrow_back_ios,
                              size: screenWidth * 0.06,
                              color: Colors.orange.shade600,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Puntos: ⭐ $points | Nivel: ${_getDifficultyName(dificultad!)}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange.shade600,
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.06),
                        ],
                      ),
                    ),
                    Text(
                      '¡Forma la palabra!',
                      style: TextStyle(
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange.shade600,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.03),
                    // Card de imagen y pista
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(screenWidth * 0.06),
                      margin: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.08,
                      ),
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
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              challenge.image,
                              fit: BoxFit.cover,
                              width: screenWidth * 0.35,
                              height: screenWidth * 0.35,
                              loadingBuilder: (
                                context,
                                child,
                                loadingProgress,
                              ) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: screenWidth * 0.35,
                                  height: screenWidth * 0.35,
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.orange.shade400,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: screenWidth * 0.35,
                                  height: screenWidth * 0.35,
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    Icons.image,
                                    size: screenWidth * 0.15,
                                    color: Colors.orange.shade400,
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          if (showHint)
                            Text(
                              challenge.hint,
                              style: TextStyle(
                                fontSize: screenWidth * 0.045,
                                color: Colors.orange.shade800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.03),
                    // Palabra formada
                    Text(
                      'Tu palabra:',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        color: Colors.orange.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child:
                          selectedLetters.isEmpty
                              ? Text(
                                'Selecciona las letras',
                                style: TextStyle(color: Colors.orange.shade200),
                              )
                              : Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 4,
                                runSpacing: 4,
                                children:
                                    selectedLetters.asMap().entries.map((
                                      entry,
                                    ) {
                                      final idx = entry.key;
                                      final letter = entry.value;
                                      return GestureDetector(
                                        onTap:
                                            () => handleSelectedLetterTap(idx),
                                        child: Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color:
                                                completed
                                                    ? Colors.green.shade400
                                                    : Colors.orange.shade100,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            letter,
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.06,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  completed
                                                      ? Colors.white
                                                      : Colors.orange.shade700,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                              ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Letras disponibles:',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        color: Colors.orange.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: screenWidth * 0.02,
                        runSpacing: screenHeight * 0.01,
                        children:
                            letters.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final letter = entry.value;
                              return GestureDetector(
                                onTap: () => handleLetterTap(idx),
                                child: Container(
                                  padding: EdgeInsets.all(screenWidth * 0.03),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: Colors.orange.shade200,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.orange.shade100,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    letter,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.05,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade700,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                    SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: showHint ? null : showHintAction,
                              icon: Icon(
                                Icons.lightbulb_outline,
                                size: screenWidth * 0.04,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Pista (-20 pts)',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.035,
                                  ),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade400,
                                padding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.02,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => initializeLevel(),
                              icon: Icon(
                                Icons.refresh,
                                size: screenWidth * 0.04,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Reiniciar',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.035,
                                  ),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade300,
                                padding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.02,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showSuccess)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              '¡Correcto!',
                              style: TextStyle(
                                fontSize: 28,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Avanzando al siguiente nivel...',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.orange.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: nextLevel,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade400,
                              ),
                              child: Text('Siguiente'),
                            ),
                          ],
                        ),
                      ),
                    if (gameOver && !gameCompleted)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              '¡Tiempo terminado!',
                              style: TextStyle(
                                fontSize: 28,
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  gameStarted = false;
                                  showDifficultySelection = true;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade400,
                              ),
                              child: Text('Volver a jugar'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          CelebrationParticles(
            isVisible: showConfetti,
            screenWidth: screenWidth,
            screenHeight: screenHeight,
          ),
          if (savingProgress)
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.shade200.withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.orange.shade400,
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        'Guardando progreso...',
                        style: TextStyle(color: Colors.orange.shade700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (saveMessage != null)
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.shade200.withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    saveMessage!,
                    style: TextStyle(color: Colors.orange.shade700),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getDifficultyName(Dificultad dificultad) {
    switch (dificultad) {
      case Dificultad.facil:
        return 'Fácil';
      case Dificultad.medio:
        return 'Medio';
      case Dificultad.dificil:
        return 'Difícil';
    }
  }

  Widget _buildNivelCard(
    String titulo,
    String descripcion,
    Dificultad nivel,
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

  void _showGameCompletedDialog() {
    // Cancelar el temporizador cuando el juego se completa
    timer?.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.orange.shade400, size: 30),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '¡Juego Completado!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '¡Felicitaciones! Has completado todos los niveles de ${_getDifficultyName(dificultad!)}.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'Puntaje final: $points puntos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  showDifficultySelection = true;
                  gameOver = false;
                  gameCompleted = false;
                  currentLevel = 0;
                  points = 0;
                  timer
                      ?.cancel(); // Asegurar que el temporizador esté cancelado
                });
              },
              child: Text(
                'Elegir otra dificultad',
                style: TextStyle(
                  color: Colors.orange.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  gameCompleted = false;
                });
                startGame();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade400,
              ),
              child: Text(
                'Jugar de nuevo',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
