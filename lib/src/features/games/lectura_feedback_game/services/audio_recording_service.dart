import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AudioRecordingService {
  static final AudioRecorder _recorder = AudioRecorder();
  static final AudioPlayer _player = AudioPlayer();

  static bool _isRecording = false;
  static bool _isPlaying = false;
  static String? _currentRecordingPath;

  /// Verifica y solicita permisos de micrófono
  static Future<bool> checkMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;

      if (status.isGranted) {
        return true;
      }

      if (status.isDenied) {
        final result = await Permission.microphone.request();
        return result.isGranted;
      }

      return false;
    } catch (e) {
      print('Error al verificar permisos de micrófono: $e');
      return false;
    }
  }

  /// Inicia la grabación de audio
  static Future<bool> startRecording() async {
    try {
      // Verificar permisos
      final hasPermission = await checkMicrophonePermission();
      if (!hasPermission) {
        print('No se tienen permisos de micrófono');
        return false;
      }

      // Verificar si ya está grabando
      if (_isRecording) {
        print('Ya se está grabando');
        return false;
      }

      // En web, usar grabación simplificada
      if (kIsWeb) {
        // Para web, usar un path temporal
        final webPath =
            '/web_temp/lectura_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: webPath,
        );

        _currentRecordingPath = webPath;
        print('✅ Grabación web iniciada');
      } else {
        // Para móvil - obtener directorio para guardar archivos
        final directory = await getApplicationDocumentsDirectory();
        final recordingsDir = Directory('${directory.path}/lectura_recordings');

        // Crear directorio si no existe
        if (!await recordingsDir.exists()) {
          await recordingsDir.create(recursive: true);
        }

        // Generar nombre único para el archivo
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'lectura_$timestamp.m4a';
        _currentRecordingPath = '${recordingsDir.path}/$fileName';

        // Configurar y iniciar grabación
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _currentRecordingPath!,
        );

        print('✅ Grabación móvil iniciada: $_currentRecordingPath');
      }

      _isRecording = true;
      print('✅ Grabación iniciada: $_currentRecordingPath');
      return true;
    } catch (e) {
      print('Error al iniciar grabación: $e');
      return false;
    }
  }

  /// Detiene la grabación de audio
  static Future<String?> stopRecording() async {
    try {
      if (!_isRecording) {
        print('No hay grabación activa');
        return null;
      }

      final path = await _recorder.stop();
      _isRecording = false;

      if (kIsWeb) {
        // En web, solo devolvemos un identificador simulado
        print('✅ Grabación web detenida');
        return _currentRecordingPath ?? 'web_recording_completed';
      }

      if (path != null && path.isNotEmpty) {
        print('✅ Grabación detenida: $path');

        // Guardar información de la grabación
        await _saveRecordingInfo(path);

        return path;
      } else {
        print('Error: No se obtuvo la ruta del archivo grabado');
        return null;
      }
    } catch (e) {
      print('Error al detener grabación: $e');
      _isRecording = false;
      return null;
    }
  }

  /// Reproduce una grabación guardada
  static Future<bool> playRecording(String filePath) async {
    try {
      if (_isPlaying) {
        await _player.stop();
      }

      await _player.play(DeviceFileSource(filePath));
      _isPlaying = true;

      // Escuchar cuando termine la reproducción
      _player.onPlayerComplete.listen((_) {
        _isPlaying = false;
      });

      print('✅ Reproduciendo: $filePath');
      return true;
    } catch (e) {
      print('Error al reproducir grabación: $e');
      return false;
    }
  }

  /// Detiene la reproducción actual
  static Future<void> stopPlayback() async {
    try {
      if (_isPlaying) {
        await _player.stop();
        _isPlaying = false;
        print('✅ Reproducción detenida');
      }
    } catch (e) {
      print('Error al detener reproducción: $e');
    }
  }

  /// Obtiene todas las grabaciones guardadas
  static Future<List<RecordingInfo>> getSavedRecordings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recordingsJson = prefs.getStringList('lectura_recordings') ?? [];

      List<RecordingInfo> recordings = [];
      for (String json in recordingsJson) {
        try {
          final Map<String, dynamic> data = jsonDecode(json);
          recordings.add(RecordingInfo.fromJson(data));
        } catch (e) {
          print('Error al parsear grabación: $e');
        }
      }

      // Ordenar por fecha (más recientes primero)
      recordings.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return recordings;
    } catch (e) {
      print('Error al obtener grabaciones guardadas: $e');
      return [];
    }
  }

  /// Guarda información de una grabación
  static Future<void> _saveRecordingInfo(String filePath) async {
    try {
      // En web, no guardamos archivos pero sí la información
      if (kIsWeb) {
        print('✅ Grabación web completada (información no persiste en web)');
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final recordingsJson = prefs.getStringList('lectura_recordings') ?? [];

      final recordingInfo = RecordingInfo(
        filePath: filePath,
        timestamp: DateTime.now(),
        duration: 0, // Se puede calcular después si es necesario
        textoId: '', // Se puede asociar con el texto leído
      );

      recordingsJson.add(jsonEncode(recordingInfo.toJson()));
      await prefs.setStringList('lectura_recordings', recordingsJson);

      print('✅ Información de grabación guardada');
    } catch (e) {
      print('Error al guardar información de grabación: $e');
    }
  }

  /// Elimina una grabación
  static Future<bool> deleteRecording(String filePath) async {
    try {
      // Eliminar archivo físico
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Eliminar de la lista guardada
      final prefs = await SharedPreferences.getInstance();
      final recordingsJson = prefs.getStringList('lectura_recordings') ?? [];

      recordingsJson.removeWhere((json) {
        try {
          final Map<String, dynamic> data = jsonDecode(json);
          return data['filePath'] == filePath;
        } catch (e) {
          return false;
        }
      });

      await prefs.setStringList('lectura_recordings', recordingsJson);

      print('✅ Grabación eliminada: $filePath');
      return true;
    } catch (e) {
      print('Error al eliminar grabación: $e');
      return false;
    }
  }

  /// Verifica si está grabando
  static bool get isRecording => _isRecording;

  /// Verifica si está reproduciendo
  static bool get isPlaying => _isPlaying;

  /// Obtiene la ruta de la grabación actual
  static String? get currentRecordingPath => _currentRecordingPath;

  /// Obtiene el player de audio para escuchar eventos
  static AudioPlayer get player => _player;

  /// Limpia recursos
  static Future<void> dispose() async {
    try {
      if (_isRecording) {
        await _recorder.stop();
        _isRecording = false;
      }

      if (_isPlaying) {
        await _player.stop();
        _isPlaying = false;
      }

      await _recorder.dispose();
      await _player.dispose();
    } catch (e) {
      print('Error al limpiar recursos de audio: $e');
    }
  }
}

/// Modelo para información de grabaciones
class RecordingInfo {
  final String filePath;
  final DateTime timestamp;
  final int duration; // en segundos
  final String textoId; // ID del texto asociado

  RecordingInfo({
    required this.filePath,
    required this.timestamp,
    required this.duration,
    required this.textoId,
  });

  Map<String, dynamic> toJson() {
    return {
      'filePath': filePath,
      'timestamp': timestamp.toIso8601String(),
      'duration': duration,
      'textoId': textoId,
    };
  }

  factory RecordingInfo.fromJson(Map<String, dynamic> json) {
    return RecordingInfo(
      filePath: json['filePath'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      duration: json['duration'] ?? 0,
      textoId: json['textoId'] ?? '',
    );
  }

  String get fileName {
    return filePath.split('/').last;
  }

  String get formattedDate {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
