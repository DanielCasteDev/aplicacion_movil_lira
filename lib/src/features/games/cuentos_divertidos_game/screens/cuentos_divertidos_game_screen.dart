import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cuento.dart';
import '../services/cuentos_divertidos_service.dart';

enum DificultadCuento { facil, medio, dificil }

class CuentosDivertidosGameScreen extends StatefulWidget {
  const CuentosDivertidosGameScreen({Key? key}) : super(key: key);

  @override
  State<CuentosDivertidosGameScreen> createState() =>
      _CuentosDivertidosGameScreenState();
}

class _CuentosDivertidosGameScreenState
    extends State<CuentosDivertidosGameScreen>
    with TickerProviderStateMixin {
  List<Cuento> cuentos = [];
  Cuento? cuentoSeleccionado;
  int paginaActual = 0;
  bool mostrarPreguntas = false;
  int preguntaActual = 0;
  String? respuestaSeleccionada;
  int puntaje = 0;
  bool mostrarResultado = false;
  int tiempoRestante = 60;
  int totalPuntos = 0;
  List<int> cuentosCompletados = [];
  late PageController _pageController;
  Timer? _timer;
  bool respuestaCorrecta = false;
  bool respuestaIncorrecta = false;

  // Nuevas variables para consistencia con otros juegos
  DificultadCuento? dificultad;
  bool mostrarSeleccionDificultad = true;
  bool juegoTerminado = false;
  int? childAge;
  bool loadingProfile = false;
  bool savingProgress = false;

  // Animaciones
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _celebrationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    cuentos = CuentosDivertidosService.obtenerCuentos();
    _pageController = PageController();

    // Inicializar animaciones
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _slideController.forward();

    // Simular carga de perfil
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        childAge = 7; // Simula edad para recomendación
        loadingProfile = false;
      });
    });
  }

  void seleccionarDificultad(DificultadCuento nivel) {
    setState(() {
      dificultad = nivel;
      mostrarSeleccionDificultad = false;
      puntaje = 0;
      paginaActual = 0;
      preguntaActual = 0;
      mostrarPreguntas = false;
      mostrarResultado = false;
      tiempoRestante = 60;
      respuestaCorrecta = false;
      respuestaIncorrecta = false;
      juegoTerminado = false;
    });

    // Filtrar cuentos por dificultad
    _filtrarCuentosPorDificultad();
  }

  void _filtrarCuentosPorDificultad() {
    // Filtrar cuentos según la dificultad seleccionada
    List<Cuento> cuentosFiltrados = [];

    switch (dificultad) {
      case DificultadCuento.facil:
        cuentosFiltrados = cuentos.where((c) => c.nivel <= 2).toList();
        break;
      case DificultadCuento.medio:
        cuentosFiltrados =
            cuentos.where((c) => c.nivel >= 2 && c.nivel <= 4).toList();
        break;
      case DificultadCuento.dificil:
        cuentosFiltrados = cuentos.where((c) => c.nivel >= 4).toList();
        break;
      default:
        cuentosFiltrados = cuentos;
    }

    // Si no hay cuentos para esa dificultad, usar todos
    if (cuentosFiltrados.isEmpty) {
      cuentosFiltrados = cuentos;
    }

    // Mostrar selección de cuento
    _mostrarSeleccionCuento(cuentosFiltrados);
  }

  void _mostrarSeleccionCuento(List<Cuento> cuentosDisponibles) {
    // Aquí podrías mostrar un modal o navegar a una pantalla de selección
    // Por ahora, seleccionamos el primer cuento disponible
    if (cuentosDisponibles.isNotEmpty) {
      seleccionarCuento(cuentosDisponibles.first);
    }
  }

  void seleccionarCuento(Cuento cuento) {
    _pageController.dispose();
    _pageController = PageController();
    setState(() {
      cuentoSeleccionado = cuento;
      paginaActual = 0;
      mostrarPreguntas = false;
      preguntaActual = 0;
      respuestaSeleccionada = null;
      puntaje = 0;
      mostrarResultado = false;
      tiempoRestante = 60;
      totalPuntos = cuento.preguntas.fold(0, (sum, p) => sum + p.puntos);
      respuestaCorrecta = false;
      respuestaIncorrecta = false;
      juegoTerminado = false;
    });
    _timer?.cancel();

    // Reiniciar animaciones
    _fadeController.reset();
    _slideController.reset();
    _fadeController.forward();
    _slideController.forward();
  }

  void iniciarTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mostrarPreguntas && tiempoRestante > 0 && !mostrarResultado) {
        setState(() {
          tiempoRestante--;
        });
        if (tiempoRestante == 0) {
          setState(() {
            mostrarResultado = true;
            juegoTerminado = true;
            cuentosCompletados.add(cuentoSeleccionado!.id);
          });
          _timer?.cancel();

          // Guardar progreso automáticamente
          _saveProgress();
        }
      }
    });
  }

  void siguientePagina() {
    if (cuentoSeleccionado != null &&
        paginaActual < cuentoSeleccionado!.contenido.length - 1) {
      setState(() {
        paginaActual++;
      });
      if (_pageController.hasClients) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
        );
      }
    } else {
      setState(() {
        mostrarPreguntas = true;
        iniciarTimer();
      });
    }
  }

  void anteriorPagina() {
    if (paginaActual > 0) {
      setState(() {
        paginaActual--;
      });
      if (_pageController.hasClients) {
        _pageController.previousPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
        );
      }
    }
  }

  void seleccionarRespuesta(String respuesta) {
    setState(() {
      respuestaSeleccionada = respuesta;
      respuestaCorrecta = false;
      respuestaIncorrecta = false;
    });
  }

  void responderPregunta() {
    if (cuentoSeleccionado == null || respuestaSeleccionada == null) return;
    final pregunta = cuentoSeleccionado!.preguntas[preguntaActual];
    if (respuestaSeleccionada == pregunta.respuestaCorrecta) {
      setState(() {
        puntaje += pregunta.puntos;
        respuestaCorrecta = true;
        respuestaIncorrecta = false;
      });
    } else {
      setState(() {
        respuestaCorrecta = false;
        respuestaIncorrecta = true;
      });
    }
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (preguntaActual < cuentoSeleccionado!.preguntas.length - 1) {
        setState(() {
          preguntaActual++;
          respuestaSeleccionada = null;
          respuestaCorrecta = false;
          respuestaIncorrecta = false;
        });
      } else {
        setState(() {
          mostrarResultado = true;
          juegoTerminado = true;
          cuentosCompletados.add(cuentoSeleccionado!.id);
        });
        _timer?.cancel();

        // Guardar progreso automáticamente
        _saveProgress();
      }
    });
  }

  void reiniciarJuego() {
    _pageController.dispose();
    _pageController = PageController();
    setState(() {
      cuentoSeleccionado = null;
      mostrarPreguntas = false;
      mostrarResultado = false;
      tiempoRestante = 60;
      respuestaCorrecta = false;
      respuestaIncorrecta = false;
      juegoTerminado = false;
      mostrarSeleccionDificultad = true;
    });
    _timer?.cancel();

    // Reiniciar animaciones
    _fadeController.reset();
    _slideController.reset();
    _fadeController.forward();
    _slideController.forward();
  }

  void _saveProgress() async {
    setState(() {
      savingProgress = true;
    });

    try {
      // Aquí implementarías el guardado real del progreso
      await Future.delayed(const Duration(seconds: 1)); // Simulación
      print('Progreso guardado exitosamente');

      // Mostrar mensaje de confirmación sutil
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Progreso guardado automáticamente'),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      print('Error al guardar progreso: $e');

      // Mostrar mensaje de error sutil
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('No se pudo guardar el progreso'),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      setState(() {
        savingProgress = false;
      });
    }
  }

  String _getDifficultyName(DificultadCuento dificultad) {
    switch (dificultad) {
      case DificultadCuento.facil:
        return 'Fácil';
      case DificultadCuento.medio:
        return 'Medio';
      case DificultadCuento.dificil:
        return 'Difícil';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    _slideController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    if (loadingProfile) {
      return _buildLoadingScreen(screenWidth, screenHeight);
    }

    if (mostrarSeleccionDificultad) {
      return _buildDifficultySelectionScreen(screenWidth, screenHeight);
    }

    if (cuentoSeleccionado == null) {
      return _buildCuentoSelectionScreen(screenWidth, screenHeight);
    }

    return _buildGameScreen(screenWidth, screenHeight);
  }

  Widget _buildLoadingScreen(double screenWidth, double screenHeight) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber.shade50, Colors.orange.shade100],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: screenWidth * 0.2,
                height: screenWidth * 0.2,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.orange.shade400,
                  ),
                  strokeWidth: 4,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Text('📚', style: TextStyle(fontSize: screenWidth * 0.12)),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Cargando cuentos...',
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.w600,
                  color: Colors.amber.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
          'Cuentos Divertidos',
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
                    Icons.auto_stories_rounded,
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
                    'Lee cuentos y responde preguntas',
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
              'Cuentos cortos y preguntas simples',
              DificultadCuento.facil,
              Color(0xFFFF6B35),
              screenWidth,
              screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildNivelCard(
              'Medio',
              'Cuentos medianos con preguntas moderadas',
              DificultadCuento.medio,
              Color(0xFFFF8E53),
              screenWidth,
              screenHeight,
            ),
            SizedBox(height: screenHeight * 0.02),
            _buildNivelCard(
              'Difícil',
              'Cuentos largos con preguntas complejas',
              DificultadCuento.dificil,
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
                            ? DificultadCuento.facil
                            : childAge! < 9
                            ? DificultadCuento.medio
                            : DificultadCuento.dificil,
                      ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade400,
                    foregroundColor: Colors.white,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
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
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCuentoSelectionScreen(double screenWidth, double screenHeight) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber.shade50, Colors.orange.shade100],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Row(
                  children: [
                    IconButton(
                      onPressed:
                          () => setState(() {
                            mostrarSeleccionDificultad = true;
                          }),
                      icon: Icon(
                        Icons.arrow_back_ios,
                        size: screenWidth * 0.06,
                        color: Colors.orange.shade600,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Selecciona un Cuento',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth * 0.06,
                          fontWeight: FontWeight.w700,
                          color: Colors.orange.shade600,
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.06),
                  ],
                ),
              ),

              // Lista de cuentos
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: ListView(
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      children:
                          cuentos.map((cuento) {
                            return Container(
                              margin: EdgeInsets.only(
                                bottom: screenHeight * 0.02,
                              ),
                              child: Card(
                                elevation: 6,
                                shadowColor: Colors.orange.withOpacity(0.3),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                color: Colors.white,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => seleccionarCuento(cuento),
                                  child: Padding(
                                    padding: EdgeInsets.all(screenWidth * 0.04),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Image.network(
                                            cuento.imagen,
                                            width: screenWidth * 0.15,
                                            height: screenWidth * 0.15,
                                            fit: BoxFit.cover,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {
                                              return Container(
                                                width: screenWidth * 0.15,
                                                height: screenWidth * 0.15,
                                                decoration: BoxDecoration(
                                                  color: Colors.orange.shade100,
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                                child: Icon(
                                                  Icons.book,
                                                  color: Colors.orange.shade600,
                                                  size: screenWidth * 0.06,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        SizedBox(width: screenWidth * 0.04),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                cuento.titulo,
                                                style: TextStyle(
                                                  color: Colors.orange.shade600,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: screenWidth * 0.045,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.01,
                                              ),
                                              Text(
                                                "${cuento.preguntas.length} preguntas • Nivel ${cuento.nivel}",
                                                style: TextStyle(
                                                  fontSize: screenWidth * 0.035,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (cuentosCompletados.contains(
                                          cuento.id,
                                        ))
                                          Container(
                                            padding: EdgeInsets.all(
                                              screenWidth * 0.02,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade100,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check_circle,
                                              color: Colors.green.shade600,
                                              size: screenWidth * 0.05,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameScreen(double screenWidth, double screenHeight) {
    double progreso =
        mostrarPreguntas && cuentoSeleccionado != null
            ? (preguntaActual + 1) / cuentoSeleccionado!.preguntas.length
            : (paginaActual + 1) / cuentoSeleccionado!.contenido.length;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber.shade50, Colors.orange.shade100],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Contenido principal del juego
              Column(
                children: [
                  // Header con información del juego
                  Container(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: reiniciarJuego,
                          icon: Icon(
                            Icons.arrow_back_ios,
                            size: screenWidth * 0.06,
                            color: Colors.orange.shade600,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Puntos: ⭐ $puntaje | ${_getDifficultyName(dificultad!)}',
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

                  // Título del juego
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      cuentoSeleccionado!.titulo,
                      style: TextStyle(
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // Área del juego
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.05),
                          child: SingleChildScrollView(
                            child:
                                mostrarResultado
                                    ? _buildResultadoScreen(
                                      screenWidth,
                                      screenHeight,
                                    )
                                    : mostrarPreguntas
                                    ? _buildPreguntasScreen(
                                      screenWidth,
                                      screenHeight,
                                      progreso,
                                    )
                                    : _buildCuentoScreen(
                                      screenWidth,
                                      screenHeight,
                                      progreso,
                                    ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Overlay para progreso guardado
              if (savingProgress)
                _buildSavingOverlay(screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultadoScreen(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (puntaje >= totalPuntos * 0.7)
            Container(
              padding: EdgeInsets.all(screenWidth * 0.05),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.orange.shade100, Colors.amber.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.emoji_events,
                color: Colors.orange.shade600,
                size: screenWidth * 0.15,
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.orange.shade100, Colors.red.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Icon(
                Icons.sentiment_satisfied_alt,
                color: Colors.red.shade300,
                size: screenWidth * 0.15,
              ),
            ),
          SizedBox(height: screenHeight * 0.03),
          Text(
            puntaje >= totalPuntos * 0.7
                ? "¡Excelente trabajo!"
                : "¡Buen intento!",
            style: TextStyle(
              fontSize: screenWidth * 0.07,
              fontWeight: FontWeight.w700,
              color:
                  puntaje >= totalPuntos * 0.7
                      ? Colors.orange.shade600
                      : Colors.red.shade400,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          if (puntaje < totalPuntos * 0.7)
            Padding(
              padding: EdgeInsets.only(
                top: screenHeight * 0.02,
                bottom: screenHeight * 0.01,
              ),
              child: Text(
                "¡Sigue practicando y lo lograrás!",
                style: TextStyle(
                  fontSize: screenWidth * 0.045,
                  color: Colors.red.shade300,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          Text(
            "Obtuviste $puntaje de $totalPuntos puntos.",
            style: TextStyle(
              fontSize: screenWidth * 0.05,
              fontWeight: FontWeight.w600,
              color: Colors.orange.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: screenHeight * 0.04),

          // Botón para volver al inicio
          SizedBox(
            width: double.infinity,
            height: screenHeight * 0.07,
            child: ElevatedButton(
              onPressed: reiniciarJuego,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: Colors.orange.withOpacity(0.3),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "🏠 Volver al Inicio",
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.02),

          SizedBox(
            width: double.infinity,
            height: screenHeight * 0.07,
            child: ElevatedButton(
              onPressed: () => seleccionarCuento(cuentoSeleccionado!),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: Colors.deepOrange.withOpacity(0.3),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "🔄 Jugar de Nuevo",
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreguntasScreen(
    double screenWidth,
    double screenHeight,
    double progreso,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Barra de progreso
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progreso,
              backgroundColor: Colors.orange.shade100,
              color: Colors.orange.shade400,
              minHeight: screenHeight * 0.015,
            ),
          ),
        ),
        SizedBox(height: screenHeight * 0.03),

        // Información de pregunta y timer
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Pregunta ${preguntaActual + 1} de ${cuentoSeleccionado!.preguntas.length}',
                style: TextStyle(
                  color: Colors.orange.shade600,
                  fontWeight: FontWeight.w700,
                  fontSize: screenWidth * 0.045,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0.01,
              ),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer,
                    color: Colors.red.shade600,
                    size: screenWidth * 0.045,
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  Text(
                    '$tiempoRestante s',
                    style: TextStyle(
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w700,
                      fontSize: screenWidth * 0.04,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: screenHeight * 0.03),

        // Pregunta
        Card(
          elevation: 6,
          shadowColor: Colors.orange.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Text(
              cuentoSeleccionado!.preguntas[preguntaActual].texto,
              style: TextStyle(
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.w700,
                color: Colors.orange.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        SizedBox(height: screenHeight * 0.03),

        // Opciones
        ...cuentoSeleccionado!.preguntas[preguntaActual].opciones.map((opcion) {
          Color borderColor = Colors.grey.shade300;
          Color fillColor = Colors.white;
          Color textColor = Colors.orange.shade600;

          if (respuestaSeleccionada == opcion) {
            if (respuestaCorrecta) {
              borderColor = Colors.green.shade400;
              fillColor = Colors.green.shade50;
              textColor = Colors.green.shade800;
            } else if (respuestaIncorrecta) {
              borderColor = Colors.red.shade400;
              fillColor = Colors.red.shade50;
              textColor = Colors.red.shade800;
            } else {
              borderColor = Colors.orange.shade400;
              fillColor = Colors.orange.shade50;
              textColor = Colors.orange.shade600;
            }
          }

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor, width: 2),
              borderRadius: BorderRadius.circular(16),
              color: fillColor,
              boxShadow: [
                BoxShadow(
                  color: borderColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => seleccionarRespuesta(opcion),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Text(
                    opcion,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: screenWidth * 0.045,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }),
        SizedBox(height: screenHeight * 0.03),

        // Botón de respuesta
        SizedBox(
          width: double.infinity,
          height: screenHeight * 0.07,
          child: ElevatedButton(
            onPressed:
                respuestaSeleccionada == null ||
                        respuestaCorrecta ||
                        respuestaIncorrecta
                    ? null
                    : responderPregunta,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade400,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              shadowColor: Colors.orange.withOpacity(0.3),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                preguntaActual < cuentoSeleccionado!.preguntas.length - 1
                    ? "Siguiente Pregunta ➡️"
                    : "Ver Resultados 🎯",
                style: TextStyle(
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCuentoScreen(
    double screenWidth,
    double screenHeight,
    double progreso,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Barra de progreso
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progreso,
              backgroundColor: Colors.orange.shade100,
              color: Colors.orange.shade400,
              minHeight: screenHeight * 0.015,
            ),
          ),
        ),
        SizedBox(height: screenHeight * 0.03),

        // Contenido del cuento
        Card(
          elevation: 6,
          shadowColor: Colors.orange.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    cuentoSeleccionado!.imagen,
                    height: screenHeight * 0.15,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: screenHeight * 0.15,
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.book,
                          color: Colors.orange.shade600,
                          size: screenWidth * 0.1,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Text(
                  cuentoSeleccionado!.contenido[paginaActual],
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    height: 1.5,
                    color: Colors.grey.shade800,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: screenHeight * 0.04),

        // Botones de navegación
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: screenHeight * 0.07,
                child: ElevatedButton(
                  onPressed: paginaActual == 0 ? null : anteriorPagina,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: Colors.orange.withOpacity(0.3),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back, size: screenWidth * 0.045),
                        SizedBox(width: screenWidth * 0.01),
                        Text(
                          "Anterior",
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: SizedBox(
                height: screenHeight * 0.07,
                child: ElevatedButton(
                  onPressed: siguientePagina,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: Colors.orange.withOpacity(0.3),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          paginaActual <
                                  cuentoSeleccionado!.contenido.length - 1
                              ? "Siguiente"
                              : "Contestar Preguntas",
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(width: screenWidth * 0.01),
                        Icon(Icons.arrow_forward, size: screenWidth * 0.045),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: screenHeight * 0.03),

        // Indicador de página
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.015,
          ),
          decoration: BoxDecoration(
            color: Colors.orange.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Text(
            "Página ${paginaActual + 1} de ${cuentoSeleccionado!.contenido.length}",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.orange.shade600,
              fontSize: screenWidth * 0.04,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSavingOverlay(double screenWidth, double screenHeight) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(screenWidth * 0.05),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: screenWidth * 0.1,
                height: screenWidth * 0.1,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.orange.shade400,
                  ),
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Guardando progreso...',
                style: TextStyle(
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNivelCard(
    String titulo,
    String descripcion,
    DificultadCuento nivel,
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
}
