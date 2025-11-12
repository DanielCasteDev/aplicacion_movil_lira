import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:confetti/confetti.dart';
import '../models/texto_lectura.dart';
import '../services/lectura_feedback_service.dart';

class LecturaFeedbackGameScreen extends StatefulWidget {
  const LecturaFeedbackGameScreen({Key? key}) : super(key: key);

  @override
  State<LecturaFeedbackGameScreen> createState() =>
      _LecturaFeedbackGameScreenState();
}

class _LecturaFeedbackGameScreenState extends State<LecturaFeedbackGameScreen>
    with TickerProviderStateMixin {
  // Controladores de animación
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _celebrationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Servicios de audio
  late FlutterTts flutterTts;
  late stt.SpeechToText speechToText;
  late ConfettiController _confettiController;

  // Estado de disponibilidad de servicios
  bool speechToTextAvailable = false;
  bool speechToTextInitialized = false;
  bool modoEmulador = false; // Modo de prueba para emuladores
  bool esAndroid = false; // Detectar si es Android

  // Estado del juego
  List<TextoLectura> textosDisponibles = [];
  TextoLectura? textoActual;
  NivelLectura? nivelSeleccionado;
  bool mostrarSeleccionNivel = true;
  bool mostrarTexto = false;
  bool grabando = false;
  bool evaluando = false;
  bool juegoTerminado = false;
  String textoReconocido = '';
  int tiempoLectura = 0;
  EvaluacionLectura? evaluacionActual;
  List<EvaluacionLectura> evaluaciones = [];
  int puntos = 0;
  int textosCompletados = 0;
  bool savingProgress = false;

  // Timer para el cronómetro
  Timer? _timer;

  // Timer para reactivar reconocimiento si se detiene
  Timer? _reactivationTimer;
  Timer? _statusCheckTimer;
  Timer? _preventiveRestartTimer;
  bool _isReactivating = false;
  String _accumulatedText = ''; // Texto acumulado de todas las sesiones

  @override
  void initState() {
    super.initState();
    print('=== INICIANDO LecturaFeedbackGameScreen ===');
    try {
      print('Inicializando animaciones...');
      _initializeAnimations();
      print('Cargando textos...');
      _loadTextos();
      print('Creando confetti controller...');
      _confettiController = ConfettiController(duration: Duration(seconds: 2));
      print('Agregando callback para servicios de audio...');
      // Inicializar servicios de audio de forma asíncrona para evitar bloqueos
      WidgetsBinding.instance.addPostFrameCallback((_) {
        print('Ejecutando callback de servicios de audio...');
        _initializeAudioServices();
      });
      print('=== initState completado exitosamente ===');
    } catch (e) {
      print('=== ERROR en initState: $e ===');
      print('Stack trace: ${StackTrace.current}');
    }
  }

  void _initializeAnimations() {
    print('Inicializando controladores de animación...');
    try {
      _fadeController = AnimationController(
        duration: Duration(milliseconds: 800),
        vsync: this,
      );
      print('Fade controller creado');

      _slideController = AnimationController(
        duration: Duration(milliseconds: 600),
        vsync: this,
      );
      print('Slide controller creado');

      _celebrationController = AnimationController(
        duration: Duration(milliseconds: 2000),
        vsync: this,
      );
      print('Celebration controller creado');

      _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
      );
      print('Fade animation creada');

      _slideAnimation = Tween<Offset>(
        begin: Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
      );
      print('Slide animation creada');

      _fadeController.forward();
      _slideController.forward();
      print('Animaciones iniciadas');
    } catch (e) {
      print('Error al inicializar animaciones: $e');
      rethrow;
    }
  }

  void _initializeAudioServices() async {
    print('=== INICIANDO SERVICIOS DE AUDIO ===');

    // Detectar plataforma
    esAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    print(
      'Plataforma detectada: ${kIsWeb ? "Web" : (esAndroid ? "Android" : "iOS")}',
    );

    // Inicializar Text-to-Speech de forma segura
    try {
      print('Inicializando Text-to-Speech...');
      flutterTts = FlutterTts();
      print('FlutterTts creado');

      await flutterTts.setLanguage('es-ES');
      print('Idioma configurado');

      await flutterTts.setPitch(1.0);
      print('Pitch configurado');

      await flutterTts.setSpeechRate(0.5);
      print('Speech rate configurado');
      print('✅ Text-to-Speech inicializado correctamente');
    } catch (e) {
      print('⚠️ Error al inicializar Text-to-Speech: $e');
      flutterTts = FlutterTts();
    }

    // Inicializar Speech-to-Text de forma completamente segura
    print('Inicializando Speech-to-Text...');
    try {
      speechToText = stt.SpeechToText();
      print('SpeechToText creado');

      // Detectar si estamos en un emulador y configurar según plataforma
      try {
        // Configuración específica para Android
        if (esAndroid) {
          print('Configurando Speech-to-Text para Android...');
        }

        final available = await speechToText
            .initialize(
              onStatus: (status) {
                print('Estado SpeechToText (inicialización): $status');
                // Detectar cuando el reconocimiento se detiene y reactivar inmediatamente
                if (mounted && grabando && !_isReactivating) {
                  if (status == 'done' ||
                      status == 'notListening' ||
                      status == 'doneNoResult') {
                    print(
                      '🔄 Estado detectado: $status - Reactivando inmediatamente desde onStatus...',
                    );
                    // Reactivar sin delay
                    _reactivationTimer?.cancel();
                    _reactivationTimer = Timer(Duration(milliseconds: 100), () {
                      if (mounted && grabando && !_isReactivating) {
                        _reactivateRecognition();
                      }
                    });
                  }
                }
              },
              onError: (error) {
                print('Error SpeechToText: $error');
                // Manejar error_speech_timeout de forma especial - no es realmente permanente
                final errorMsg = error.toString().toLowerCase();
                final isTimeoutError =
                    errorMsg.contains('timeout') ||
                    errorMsg.contains('error_speech_timeout');

                if (mounted && grabando) {
                  // Si hay un error pero estamos grabando, intentar reactivar
                  print(
                    '⚠️ Error durante reconocimiento: $error. ${isTimeoutError ? "Es un timeout, reintentando..." : "Intentando continuar..."}',
                  );

                  // Para errores de timeout, esperar un poco más antes de reactivar
                  final delay =
                      isTimeoutError
                          ? Duration(seconds: 2)
                          : Duration(seconds: 1);

                  _reactivationTimer?.cancel();
                  _reactivationTimer = Timer(delay, () {
                    if (mounted && grabando && !_isReactivating) {
                      _reactivateRecognition();
                    }
                  });

                  // Solo mostrar mensaje si no es un timeout (son muy comunes)
                  if (!isTimeoutError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Error en reconocimiento de voz: ${error.toString()}. Reintentando...',
                        ),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
            )
            .timeout(
              Duration(seconds: esAndroid ? 5 : 3), // Más tiempo para Android
              onTimeout: () {
                print(
                  '⚠️ Timeout al inicializar SpeechToText - ${esAndroid ? "Android" : "iOS"} ${kDebugMode ? "(Debug mode)" : ""}',
                );
                modoEmulador = kDebugMode; // Solo modo emulador en debug
                return false;
              },
            );

        if (!available) {
          print('⚠️ Speech-to-Text no disponible - Activando modo emulador');
          modoEmulador = true;
        }

        speechToTextAvailable = available;
        speechToTextInitialized = true;
        print(
          'SpeechToText inicializado, disponible: $available, Modo emulador: $modoEmulador',
        );

        if (!available) {
          print('Speech-to-Text no está disponible en este dispositivo');
          if (mounted) {
            String mensaje;
            Color color;

            if (modoEmulador) {
              mensaje =
                  esAndroid
                      ? 'Modo emulador Android activado. El reconocimiento de voz funciona mejor en dispositivos físicos Android.'
                      : 'Modo emulador iOS activado. El reconocimiento de voz no funciona en simuladores iOS. Prueba en un dispositivo físico.';
              color = Colors.blue;
            } else {
              mensaje =
                  esAndroid
                      ? 'El reconocimiento de voz no está disponible en este dispositivo Android. Verifica los permisos de micrófono.'
                      : 'El reconocimiento de voz no está disponible en este dispositivo iOS. El juego funcionará sin esta función.';
              color = Colors.orange;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(mensaje),
                backgroundColor: color,
                duration: Duration(seconds: 6),
              ),
            );
          }
        } else {
          print('Verificando permisos de micrófono...');
          try {
            final hasPermission = await speechToText.hasPermission.timeout(
              Duration(seconds: 3),
              onTimeout: () {
                print('⚠️ Timeout al verificar permisos');
                return false;
              },
            );
            print('Permisos de micrófono: $hasPermission');

            if (!hasPermission) {
              print('No hay permisos de micrófono');
              speechToTextAvailable = false;
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Se necesitan permisos de micrófono para usar esta función. Ve a Configuración > Privacidad > Micrófono para habilitarlo.',
                    ),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 5),
                  ),
                );
              }
            } else {
              print('✅ Speech-to-Text completamente configurado y listo');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '¡Reconocimiento de voz activado! Ahora puedes leer en voz alta.',
                    ),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            }
          } catch (e) {
            print('⚠️ Error al verificar permisos: $e');
            speechToTextAvailable = false;
          }
        }
      } catch (e) {
        print('⚠️ Error al inicializar SpeechToText: $e');
        speechToTextAvailable = false;
        speechToTextInitialized = false;
      }
    } catch (e) {
      print('⚠️ Error crítico al inicializar Speech-to-Text: $e');
      speechToTextAvailable = false;
      speechToTextInitialized = false;
      speechToText = stt.SpeechToText();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'El reconocimiento de voz no está disponible. El juego funcionará sin esta función.',
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 4),
          ),
        );
      }
    }

    print('=== SERVICIOS DE AUDIO INICIALIZADOS EXITOSAMENTE ===');
    print('SpeechToText disponible: $speechToTextAvailable');
  }

  void _loadTextos() {
    print('Cargando textos de lectura...');
    try {
      textosDisponibles = LecturaFeedbackService.obtenerTextosLectura();
      print('Textos cargados exitosamente: ${textosDisponibles.length} textos');
    } catch (e) {
      print('Error al cargar textos: $e');
      textosDisponibles = []; // Lista vacía como fallback
    }
  }

  void _seleccionarNivel(NivelLectura nivel) {
    setState(() {
      nivelSeleccionado = nivel;
      mostrarSeleccionNivel = false;
      _seleccionarTextoAleatorio();
    });
  }

  void _seleccionarTextoAleatorio() {
    final textosNivel =
        textosDisponibles.where((t) => t.nivel == nivelSeleccionado).toList();

    if (textosNivel.isNotEmpty) {
      final random = Random();
      textoActual = textosNivel[random.nextInt(textosNivel.length)];
      setState(() {
        mostrarTexto = true;
      });
    }
  }

  void _iniciarLectura() async {
    if (textoActual == null) return;

    print('=== INICIANDO LECTURA ===');

    setState(() {
      grabando = true;
      tiempoLectura = 0;
      textoReconocido = '';
      _accumulatedText =
          ''; // Resetear texto acumulado solo al iniciar nueva lectura
    });

    // Iniciar cronómetro primero
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          tiempoLectura++;
        });
      }
    });

    // Verificar si Speech-to-Text está disponible
    if (!speechToTextAvailable || !speechToTextInitialized) {
      print('⚠️ Speech-to-Text no está disponible, iniciando modo simulado');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'El reconocimiento de voz no está disponible. Usando modo de práctica.',
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }

      return;
    }

    try {
      // Iniciar el reconocimiento de voz
      try {
        final hasPermission = await speechToText.hasPermission.timeout(
          Duration(seconds: 2),
          onTimeout: () {
            print('⚠️ Timeout al verificar permisos');
            return false;
          },
        );

        if (!hasPermission) {
          throw Exception('Se necesitan permisos de micrófono');
        }

        // Iniciar reconocimiento de voz PRIMERO
        print('🎤 Iniciando reconocimiento de voz...');
        // NO resetear _accumulatedText aquí - solo se resetea al presionar Detener
        await _startListeningSession();

        print('✅ Reconocimiento de voz iniciado correctamente');

        // Iniciar timer para verificar el estado del reconocimiento periódicamente
        // Verificamos cada 200ms para reactivar inmediatamente si se detiene
        _statusCheckTimer = Timer.periodic(Duration(milliseconds: 200), (
          timer,
        ) {
          if (!mounted || !grabando) {
            timer.cancel();
            return;
          }

          final isListening = speechToText.isListening;
          if (!isListening && !_isReactivating) {
            print(
              '⚠️ Reconocimiento se detuvo. Estado isListening: $isListening - Reactivando inmediatamente...',
            );
            // Reactivar inmediatamente sin delay
            _reactivateRecognition();
          }
        });
      } catch (e) {
        print('⚠️ Error específico en reconocimiento de voz: $e');
        throw e;
      }
    } catch (e) {
      print('=== ERROR al iniciar lectura: $e ===');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error al iniciar el reconocimiento de voz. El juego continuará sin esta función.',
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Inicia una sesión de reconocimiento de voz con reinicio preventivo
  Future<void> _startListeningSession() async {
    try {
      // Detener cualquier sesión anterior
      try {
        await speechToText.stop();
      } catch (e) {
        // Ignorar errores al detener
      }

      await Future.delayed(Duration(milliseconds: 100));

      // Mostrar el texto acumulado inmediatamente al reiniciar
      if (mounted && grabando && _accumulatedText.isNotEmpty) {
        setState(() {
          textoReconocido = _accumulatedText;
        });
        print('📝 Restaurando texto acumulado: $_accumulatedText');
      }

      await speechToText.listen(
        onResult: (result) {
          if (mounted && grabando) {
            // Acumular el texto reconocido
            if (result.recognizedWords.isNotEmpty) {
              // Si el resultado final está completo, agregarlo al texto acumulado
              if (result.finalResult) {
                if (_accumulatedText.isNotEmpty &&
                    !_accumulatedText.endsWith(' ')) {
                  _accumulatedText += ' ';
                }
                _accumulatedText += result.recognizedWords;
                print(
                  '✅ Texto final agregado al acumulado: ${result.recognizedWords}',
                );
              }

              // Mostrar texto acumulado + resultado parcial actual
              final displayText =
                  result.finalResult
                      ? _accumulatedText
                      : _accumulatedText +
                          (result.recognizedWords.isNotEmpty
                              ? ' ' + result.recognizedWords
                              : '');

              setState(() {
                textoReconocido = displayText.trim();
                print(
                  'Texto reconocido: ${result.recognizedWords} (Acumulado: $_accumulatedText)',
                );
                if (result.hasConfidenceRating && result.confidence > 0) {
                  print(
                    'Confianza: ${(result.confidence * 100).toStringAsFixed(1)}%',
                  );
                }
              });
            } else if (result.finalResult && result.recognizedWords.isEmpty) {
              // Si el resultado está vacío pero es final, mantener el texto acumulado
              if (mounted && grabando && _accumulatedText.isNotEmpty) {
                setState(() {
                  textoReconocido = _accumulatedText;
                });
              }
            }
          }
        },
        localeId: esAndroid ? 'es-ES' : 'es-ES',
        listenFor: Duration(seconds: 25), // Sesión corta de 25 segundos
        pauseFor: Duration(seconds: 30), // 30 segundos de pausa
        partialResults: true,
        onSoundLevelChange: (level) {
          if (mounted) {
            print('Nivel de sonido: $level');
          }
        },
        cancelOnError: false,
        listenMode:
            esAndroid ? stt.ListenMode.dictation : stt.ListenMode.confirmation,
      );

      // Reiniciar preventivamente cada 20 segundos para evitar que expire
      _preventiveRestartTimer?.cancel();
      _preventiveRestartTimer = Timer(Duration(seconds: 20), () {
        if (mounted && grabando && !_isReactivating) {
          print('🔄 Reinicio preventivo del reconocimiento (cada 20s)...');
          _startListeningSession();
        }
      });
    } catch (e) {
      print('⚠️ Error al iniciar sesión de reconocimiento: $e');
      // Intentar reactivar después de un delay
      if (mounted && grabando) {
        _reactivationTimer?.cancel();
        _reactivationTimer = Timer(Duration(milliseconds: 500), () {
          if (mounted && grabando && !_isReactivating) {
            _startListeningSession();
          }
        });
      }
    }
  }

  /// Reactiva el reconocimiento de voz si se detiene inesperadamente
  Future<void> _reactivateRecognition() async {
    if (_isReactivating ||
        !grabando ||
        !speechToTextAvailable ||
        !speechToTextInitialized) {
      return;
    }

    _isReactivating = true;
    print('🔄 Intentando reactivar reconocimiento de voz...');

    // Esperar un momento muy corto antes de reactivar para evitar loops
    await Future.delayed(Duration(milliseconds: 50));

    if (!mounted || !grabando) {
      _isReactivating = false;
      return;
    }

    try {
      // Verificar si el reconocimiento está activo
      final isListening = speechToText.isListening;
      print('Estado actual de listening: $isListening');

      if (!isListening) {
        print('🔄 Reactivando reconocimiento de voz...');

        // Verificar permisos antes de reactivar
        final hasPermission = await speechToText.hasPermission.timeout(
          Duration(seconds: 2),
          onTimeout: () {
            print('⚠️ Timeout al verificar permisos para reactivación');
            return false;
          },
        );

        if (!hasPermission) {
          print('⚠️ No hay permisos para reactivar');
          _isReactivating = false;
          return;
        }

        // Reactivar el reconocimiento usando el método de sesión
        await _startListeningSession();

        // Reiniciar el timer de verificación de estado si no está activo
        if (_statusCheckTimer == null || !_statusCheckTimer!.isActive) {
          _statusCheckTimer = Timer.periodic(Duration(milliseconds: 200), (
            timer,
          ) {
            if (!mounted || !grabando) {
              timer.cancel();
              return;
            }

            final isListening = speechToText.isListening;
            if (!isListening && !_isReactivating) {
              print(
                '⚠️ Reconocimiento se detuvo nuevamente. Estado isListening: $isListening - Reactivando...',
              );
              _reactivateRecognition();
            }
          });
        }

        print('✅ Reconocimiento reactivado correctamente');
      } else {
        print('✅ El reconocimiento ya está activo');
        _isReactivating = false;
      }
    } catch (e) {
      print('⚠️ Error al reactivar reconocimiento: $e');
      _isReactivating = false;

      // Intentar nuevamente después de un delay más largo
      if (mounted && grabando) {
        _reactivationTimer?.cancel();
        _reactivationTimer = Timer(Duration(seconds: 3), () {
          if (mounted && grabando && !_isReactivating) {
            _reactivateRecognition();
          }
        });
      }
    }
  }

  void _detenerLectura() async {
    print('=== DETENIENDO LECTURA ===');
    try {
      // Detener Speech-to-Text solo si está disponible
      if (speechToTextAvailable && speechToTextInitialized) {
        try {
          await speechToText.stop().timeout(
            Duration(seconds: 2),
            onTimeout: () {
              print('⚠️ Timeout al detener SpeechToText');
            },
          );
        } catch (e) {
          print('⚠️ Error al detener SpeechToText: $e');
        }
      }

      _timer?.cancel();
      _reactivationTimer?.cancel();
      _statusCheckTimer?.cancel();
      _preventiveRestartTimer?.cancel();
      _isReactivating = false;

      // Asegurar que el texto reconocido final incluya todo lo acumulado
      if (mounted &&
          _accumulatedText.isNotEmpty &&
          textoReconocido != _accumulatedText) {
        setState(() {
          textoReconocido = _accumulatedText;
        });
      }

      if (mounted) {
        setState(() {
          grabando = false;
          evaluando = true;
          // NO resetear _accumulatedText aquí - se resetea al iniciar nueva lectura
        });
      }

      // Evaluar la lectura
      if (textoActual != null) {
        // Si no hay texto reconocido, crear una evaluación simulada
        String textoParaEvaluar =
            textoReconocido.isNotEmpty
                ? textoReconocido
                : textoActual!
                    .contenido; // Usar el texto original como fallback

        final evaluacion = LecturaFeedbackService.evaluarLectura(
          texto: textoActual!,
          audioTranscripcion: textoParaEvaluar,
          tiempoLectura: tiempoLectura,
        );

        if (mounted) {
          setState(() {
            evaluacionActual = evaluacion;
            evaluaciones.add(evaluacion);
            puntos += _calcularPuntos(evaluacion);
            textosCompletados++;
          });

          // Mostrar celebración si la evaluación es buena
          if (evaluacion.fluidez >= 80) {
            _mostrarCelebracion();
          }
        }
      }

      if (mounted) {
        setState(() {
          evaluando = false;
        });
      }

      print('✅ Lectura detenida correctamente');
    } catch (e) {
      print('=== ERROR al detener lectura: $e ===');
      if (mounted) {
        setState(() {
          grabando = false;
          evaluando = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al procesar la lectura: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  int _calcularPuntos(EvaluacionLectura evaluacion) {
    int puntosBase = 50;
    int puntosFluidez = (evaluacion.fluidez * 0.5).round();
    int puntosVelocidad = evaluacion.velocidadLectura >= 80 ? 20 : 10;
    int puntosPrecision = (evaluacion.precisionLectura * 0.3).round();

    return puntosBase + puntosFluidez + puntosVelocidad + puntosPrecision;
  }

  void _mostrarCelebracion() {
    _celebrationController.forward();
    _confettiController.play();
  }

  void _siguienteTexto() {
    if (textosCompletados >= 3) {
      _terminarJuego();
    } else {
      _seleccionarTextoAleatorio();
      setState(() {
        evaluacionActual = null;
        textoReconocido = '';
        tiempoLectura = 0;
      });
    }
  }

  void _terminarJuego() async {
    setState(() {
      juegoTerminado = true;
    });

    // Guardar progreso
    await _saveProgress();
  }

  Future<void> _saveProgress() async {
    setState(() {
      savingProgress = true;
    });

    try {
      await LecturaFeedbackService.saveProgress(
        puntos: puntos,
        textosCompletados: textosCompletados,
        nivel: nivelSeleccionado ?? NivelLectura.facil,
        evaluaciones: evaluaciones,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Progreso guardado exitosamente'),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      print('Error al guardar progreso: $e');
    } finally {
      setState(() {
        savingProgress = false;
      });
    }
  }

  void _reiniciarJuego() {
    setState(() {
      mostrarSeleccionNivel = true;
      mostrarTexto = false;
      juegoTerminado = false;
      textoActual = null;
      nivelSeleccionado = null;
      evaluacionActual = null;
      textoReconocido = '';
      _accumulatedText = '';
      tiempoLectura = 0;
      puntos = 0;
      textosCompletados = 0;
      evaluaciones.clear();
    });
  }

  @override
  void dispose() {
    try {
      _fadeController.dispose();
      _slideController.dispose();
      _celebrationController.dispose();
      _confettiController.dispose();
      _timer?.cancel();
      _reactivationTimer?.cancel();
      _statusCheckTimer?.cancel();
      _preventiveRestartTimer?.cancel();

      // Detener servicios de audio de forma segura
      flutterTts.stop().catchError((e) => print('Error al detener TTS: $e'));
      speechToText.stop().catchError((e) => print('Error al detener STT: $e'));
    } catch (e) {
      print('Error en dispose: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Lectura con Feedback',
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
                    '$puntos pts',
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
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.all(screenWidth * 0.06),
                child: Column(
                  children: [
                    if (mostrarSeleccionNivel)
                      _buildSeleccionNivel(screenWidth, screenHeight),
                    if (mostrarTexto && !juegoTerminado)
                      _buildPantallaLectura(screenWidth, screenHeight),
                    if (evaluacionActual != null)
                      _buildPantallaEvaluacion(screenWidth, screenHeight),
                    if (juegoTerminado)
                      _buildPantallaFinal(screenWidth, screenHeight),
                  ],
                ),
              ),
              // Confetti overlay
              if (_celebrationController.isAnimating)
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: 3.14159 / 2, // Downward
                    emissionFrequency: 0.05,
                    numberOfParticles: 20,
                    maxBlastForce: 100,
                    minBlastForce: 80,
                    gravity: 0.3,
                    colors: [
                      Color(0xFFFF6B35),
                      Color(0xFFFF8E53),
                      Color(0xFFFFA726),
                      Color(0xFFFF7043),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeleccionNivel(double screenWidth, double screenHeight) {
    return Column(
      children: [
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
                Icons.record_voice_over,
                size: screenWidth * 0.15,
                color: Color(0xFFFF6B35),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Elige tu nivel de lectura',
                style: TextStyle(
                  fontSize: screenWidth * 0.055,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3748),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Lee en voz alta y recibe feedback sobre tu pronunciación',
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
        _buildNivelCard(
          'Fácil',
          'Textos cortos y simples',
          NivelLectura.facil,
          Color(0xFFFF6B35),
          screenWidth,
          screenHeight,
        ),
        SizedBox(height: screenHeight * 0.02),
        _buildNivelCard(
          'Medio',
          'Textos de longitud media',
          NivelLectura.medio,
          Color(0xFFFF8E53),
          screenWidth,
          screenHeight,
        ),
        SizedBox(height: screenHeight * 0.02),
        _buildNivelCard(
          'Difícil',
          'Textos largos y complejos',
          NivelLectura.dificil,
          Color(0xFFFFA726),
          screenWidth,
          screenHeight,
        ),
      ],
    );
  }

  Widget _buildNivelCard(
    String titulo,
    String descripcion,
    NivelLectura nivel,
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
        onTap: () => _seleccionarNivel(nivel),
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

  Widget _buildPantallaLectura(double screenWidth, double screenHeight) {
    if (textoActual == null) return SizedBox.shrink();

    return Column(
      children: [
        // Información del texto
        Container(
          padding: EdgeInsets.all(screenWidth * 0.05),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Color(0xFFFF6B35).withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    textoActual!.imagen,
                    style: TextStyle(fontSize: screenWidth * 0.08),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          textoActual!.titulo,
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.w600,
                            color:
                                Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                        Text(
                          textoActual!.descripcion,
                          style: TextStyle(
                            fontSize: screenWidth * 0.035,
                            color: Color(0xFF718096),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoChip(
                    Icons.timer,
                    '${textoActual!.tiempoEstimadoLectura}s',
                    screenWidth,
                  ),
                  _buildInfoChip(
                    Icons.book,
                    '${textoActual!.contenido.split(' ').length} palabras',
                    screenWidth,
                  ),
                  _buildInfoChip(
                    Icons.star,
                    _getDifficultyName(textoActual!.nivel),
                    screenWidth,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.03),

        // Texto a leer
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(screenWidth * 0.05),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Color(0xFFFF6B35).withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFF6B35).withValues(alpha: 0.1),
                blurRadius: 15,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Text(
            textoActual!.contenido,
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              height: 1.6,
              color: Color(0xFF2D3748),
            ),
            textAlign: TextAlign.justify,
          ),
        ),
        SizedBox(height: screenHeight * 0.03),

        // Cronómetro y estado
        if (grabando) ...[
          Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Color(0xFFFF6B35).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Color(0xFFFF6B35).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Text(
                  'Escuchando tu lectura... ${tiempoLectura}s',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF6B35),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
        ],

        // Botones de control
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: grabando ? _detenerLectura : _iniciarLectura,
                icon: Icon(
                  grabando ? Icons.stop : Icons.mic,
                  color: Colors.white,
                ),
                label: Text(
                  grabando ? 'Detener Lectura' : 'Iniciar Lectura',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: grabando ? Colors.red : Color(0xFFFF6B35),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),

        // Texto reconocido (si está grabando)
        if (grabando && textoReconocido.isNotEmpty) ...[
          SizedBox(height: screenHeight * 0.02),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Color(0xFFE8F5E8),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.mic, color: Colors.green.shade700, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Texto reconocido:',
                      style: TextStyle(
                        fontSize: screenWidth * 0.035,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  textoReconocido,
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    color: Color(0xFF2D3748),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade600,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'El sistema está escuchando y convirtiendo tu voz en texto',
                        style: TextStyle(
                          fontSize: screenWidth * 0.03,
                          color: Colors.blue.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String text, double screenWidth) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(0xFFFF6B35).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFFFF6B35).withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Color(0xFFFF6B35), size: 16),
          SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: Color(0xFFFF6B35),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPantallaEvaluacion(double screenWidth, double screenHeight) {
    if (evaluacionActual == null) return SizedBox.shrink();

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(screenWidth * 0.05),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFF6B35).withValues(alpha: 0.1),
                Color(0xFFFF8E53).withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Color(0xFFFF6B35).withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.analytics,
                size: screenWidth * 0.1,
                color: Color(0xFFFF6B35),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                '¡Excelente lectura!',
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3748),
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Aquí está tu evaluación:',
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.03),

        // Métricas de evaluación
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Fluidez',
                '${evaluacionActual!.fluidez.toStringAsFixed(1)}%',
                evaluacionActual!.nivelFluidez,
                Icons.speed,
                screenWidth,
                screenHeight,
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: _buildMetricCard(
                'Velocidad',
                '${evaluacionActual!.velocidadLectura.toStringAsFixed(0)} ppm',
                evaluacionActual!.nivelVelocidad,
                Icons.timer,
                screenWidth,
                screenHeight,
              ),
            ),
          ],
        ),
        SizedBox(height: screenHeight * 0.02),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Precisión',
                '${evaluacionActual!.precisionLectura.toStringAsFixed(1)}%',
                _getPrecisionLevel(evaluacionActual!.precisionLectura),
                Icons.center_focus_strong,
                screenWidth,
                screenHeight,
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: _buildMetricCard(
                'Tiempo',
                '${evaluacionActual!.tiempoLectura}s',
                'Perfecto',
                Icons.access_time,
                screenWidth,
                screenHeight,
              ),
            ),
          ],
        ),

        // Errores encontrados
        if (evaluacionActual!.palabrasIncorrectas.isNotEmpty ||
            evaluacionActual!.palabrasOmitidas.isNotEmpty) ...[
          SizedBox(height: screenHeight * 0.03),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Color(0xFFFF9800).withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Áreas de mejora:',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE65100),
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                if (evaluacionActual!.palabrasIncorrectas.isNotEmpty) ...[
                  Text(
                    'Palabras incorrectas: ${evaluacionActual!.palabrasIncorrectas.join(', ')}',
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
                if (evaluacionActual!.palabrasOmitidas.isNotEmpty) ...[
                  Text(
                    'Palabras omitidas: ${evaluacionActual!.palabrasOmitidas.join(', ')}',
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],

        SizedBox(height: screenHeight * 0.03),

        // Botón siguiente
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _siguienteTexto,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFFF6B35),
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              textosCompletados >= 3
                  ? 'Ver Resultados Finales'
                  : 'Siguiente Texto',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: screenWidth * 0.04,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String titulo,
    String valor,
    String nivel,
    IconData icon,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFFF6B35).withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFF6B35).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Color(0xFFFF6B35), size: screenWidth * 0.06),
          SizedBox(height: screenHeight * 0.01),
          Text(
            titulo,
            style: TextStyle(
              fontSize: screenWidth * 0.035,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            valor,
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.w700,
              color: Color(0xFFFF6B35),
            ),
          ),
          SizedBox(height: screenHeight * 0.005),
          Text(
            nivel,
            style: TextStyle(
              fontSize: screenWidth * 0.03,
              color: Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPantallaFinal(double screenWidth, double screenHeight) {
    final promedioFluidez =
        evaluaciones.isNotEmpty
            ? evaluaciones.map((e) => e.fluidez).reduce((a, b) => a + b) /
                evaluaciones.length
            : 0.0;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(screenWidth * 0.06),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFF6B35).withValues(alpha: 0.1),
                Color(0xFFFF8E53).withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Color(0xFFFF6B35).withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.emoji_events,
                size: screenWidth * 0.15,
                color: Color(0xFFFF6B35),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                '¡Juego Completado!',
                style: TextStyle(
                  fontSize: screenWidth * 0.06,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3748),
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Has terminado todas las lecturas',
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.04),

        // Resumen de resultados
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(screenWidth * 0.05),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Color(0xFFFF6B35).withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Text(
                'Resumen de tu desempeño',
                style: TextStyle(
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildResultItem(
                    'Puntos',
                    '$puntos',
                    Icons.star,
                    screenWidth,
                  ),
                  _buildResultItem(
                    'Textos',
                    '$textosCompletados',
                    Icons.book,
                    screenWidth,
                  ),
                  _buildResultItem(
                    'Fluidez',
                    '${promedioFluidez.toStringAsFixed(1)}%',
                    Icons.speed,
                    screenWidth,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: screenHeight * 0.04),

        // Botones de acción
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _reiniciarJuego,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Color(0xFFFF6B35)),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Jugar de Nuevo',
                  style: TextStyle(
                    color: Color(0xFFFF6B35),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF6B35),
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Volver al Inicio',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultItem(
    String titulo,
    String valor,
    IconData icon,
    double screenWidth,
  ) {
    return Column(
      children: [
        Icon(icon, color: Color(0xFFFF6B35), size: screenWidth * 0.06),
        SizedBox(height: 8),
        Text(
          titulo,
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            color: Color(0xFF718096),
          ),
        ),
        Text(
          valor,
          style: TextStyle(
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.w700,
            color: Color(0xFFFF6B35),
          ),
        ),
      ],
    );
  }

  String _getDifficultyName(NivelLectura nivel) {
    switch (nivel) {
      case NivelLectura.facil:
        return 'Fácil';
      case NivelLectura.medio:
        return 'Medio';
      case NivelLectura.dificil:
        return 'Difícil';
    }
  }

  String _getPrecisionLevel(double precision) {
    if (precision >= 90) return 'Excelente';
    if (precision >= 80) return 'Muy bueno';
    if (precision >= 70) return 'Bueno';
    if (precision >= 60) return 'Regular';
    return 'Necesita mejorar';
  }
}
