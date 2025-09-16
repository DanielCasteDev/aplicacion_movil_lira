class Pregunta {
  final int id;
  final String texto;
  final List<String> opciones;
  final String respuestaCorrecta;
  final int puntos;

  Pregunta({
    required this.id,
    required this.texto,
    required this.opciones,
    required this.respuestaCorrecta,
    required this.puntos,
  });
}

class Cuento {
  final int id;
  final String titulo;
  final List<String> contenido;
  final List<Pregunta> preguntas;
  final String imagen;
  final int nivel;
  final int grupoEdad;

  Cuento({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.preguntas,
    required this.imagen,
    required this.nivel,
    required this.grupoEdad,
  });
}
