enum NivelLectura { facil, medio, dificil }

enum TipoTexto { cuento, poema, adivinanza, historia }

class TextoLectura {
  final int id;
  final String titulo;
  final String contenido;
  final TipoTexto tipo;
  final NivelLectura nivel;
  final int grupoEdad;
  final String imagen;
  final List<String> palabrasClave;
  final int tiempoEstimadoLectura; // en segundos
  final String descripcion;

  TextoLectura({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.tipo,
    required this.nivel,
    required this.grupoEdad,
    required this.imagen,
    required this.palabrasClave,
    required this.tiempoEstimadoLectura,
    required this.descripcion,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'tipo': tipo.name,
      'nivel': nivel.name,
      'grupoEdad': grupoEdad,
      'imagen': imagen,
      'palabrasClave': palabrasClave,
      'tiempoEstimadoLectura': tiempoEstimadoLectura,
      'descripcion': descripcion,
    };
  }

  factory TextoLectura.fromJson(Map<String, dynamic> json) {
    return TextoLectura(
      id: json['id'],
      titulo: json['titulo'],
      contenido: json['contenido'],
      tipo: TipoTexto.values.firstWhere((e) => e.name == json['tipo']),
      nivel: NivelLectura.values.firstWhere((e) => e.name == json['nivel']),
      grupoEdad: json['grupoEdad'],
      imagen: json['imagen'],
      palabrasClave: List<String>.from(json['palabrasClave']),
      tiempoEstimadoLectura: json['tiempoEstimadoLectura'],
      descripcion: json['descripcion'],
    );
  }
}

class EvaluacionLectura {
  final int textoId;
  final double velocidadLectura; // palabras por minuto
  final double precisionLectura; // porcentaje de palabras correctas
  final List<String> palabrasIncorrectas;
  final List<String> palabrasOmitidas;
  final int tiempoLectura; // en segundos
  final double fluidez; // puntuación de fluidez (0-100)
  final DateTime fechaEvaluacion;
  final Map<String, dynamic> detallesTecnicos;

  EvaluacionLectura({
    required this.textoId,
    required this.velocidadLectura,
    required this.precisionLectura,
    required this.palabrasIncorrectas,
    required this.palabrasOmitidas,
    required this.tiempoLectura,
    required this.fluidez,
    required this.fechaEvaluacion,
    required this.detallesTecnicos,
  });

  Map<String, dynamic> toJson() {
    return {
      'textoId': textoId,
      'velocidadLectura': velocidadLectura,
      'precisionLectura': precisionLectura,
      'palabrasIncorrectas': palabrasIncorrectas,
      'palabrasOmitidas': palabrasOmitidas,
      'tiempoLectura': tiempoLectura,
      'fluidez': fluidez,
      'fechaEvaluacion': fechaEvaluacion.toIso8601String(),
      'detallesTecnicos': detallesTecnicos,
    };
  }

  factory EvaluacionLectura.fromJson(Map<String, dynamic> json) {
    return EvaluacionLectura(
      textoId: json['textoId'],
      velocidadLectura: json['velocidadLectura'].toDouble(),
      precisionLectura: json['precisionLectura'].toDouble(),
      palabrasIncorrectas: List<String>.from(json['palabrasIncorrectas']),
      palabrasOmitidas: List<String>.from(json['palabrasOmitidas']),
      tiempoLectura: json['tiempoLectura'],
      fluidez: json['fluidez'].toDouble(),
      fechaEvaluacion: DateTime.parse(json['fechaEvaluacion']),
      detallesTecnicos: Map<String, dynamic>.from(json['detallesTecnicos']),
    );
  }

  String get nivelFluidez {
    if (fluidez >= 90) return 'Excelente';
    if (fluidez >= 80) return 'Muy bueno';
    if (fluidez >= 70) return 'Bueno';
    if (fluidez >= 60) return 'Regular';
    return 'Necesita mejorar';
  }

  String get nivelVelocidad {
    if (velocidadLectura >= 120) return 'Muy rápido';
    if (velocidadLectura >= 100) return 'Rápido';
    if (velocidadLectura >= 80) return 'Normal';
    if (velocidadLectura >= 60) return 'Lento';
    return 'Muy lento';
  }
}
