enum TipoItem { animal, objeto }

enum NivelDificultad { facil, medio, dificil }

class ItemVocal {
  final String nombre;
  final String imagen;
  final String vocal;
  final TipoItem tipo;
  final NivelDificultad dificultad;

  const ItemVocal({
    required this.nombre,
    required this.imagen,
    required this.vocal,
    required this.tipo,
    required this.dificultad,
  });

  int get dificultadNumerica {
    switch (dificultad) {
      case NivelDificultad.facil:
        return 1;
      case NivelDificultad.medio:
        return 2;
      case NivelDificultad.dificil:
        return 3;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'imagen': imagen,
      'vocal': vocal,
      'tipo': tipo.name,
      'dificultad': dificultad.name,
    };
  }

  factory ItemVocal.fromJson(Map<String, dynamic> json) {
    return ItemVocal(
      nombre: json['nombre'],
      imagen: json['imagen'],
      vocal: json['vocal'],
      tipo: TipoItem.values.firstWhere((e) => e.name == json['tipo']),
      dificultad: NivelDificultad.values.firstWhere(
        (e) => e.name == json['dificultad'],
      ),
    );
  }
}

class ItemsVocales {
  // Items organizados por dificultad - EXACTAMENTE como en React
  static const Map<NivelDificultad, List<ItemVocal>> itemsPorDificultad = {
    NivelDificultad.facil: [
      ItemVocal(
        nombre: "Águila",
        imagen: "🦅",
        vocal: "A",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      ),
      ItemVocal(
        nombre: "Abeja",
        imagen: "🐝",
        vocal: "A",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      ),
      ItemVocal(
        nombre: "Elefante",
        imagen: "🐘",
        vocal: "E",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      ),
      ItemVocal(
        nombre: "Estrella",
        imagen: "⭐",
        vocal: "E",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.facil,
      ),
      ItemVocal(
        nombre: "Iguana",
        imagen: "🦎",
        vocal: "I",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      ),
      ItemVocal(
        nombre: "Oso",
        imagen: "🐻",
        vocal: "O",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.facil,
      ),
      ItemVocal(
        nombre: "Avión",
        imagen: "✈️",
        vocal: "A",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.facil,
      ),
    ],
    NivelDificultad.medio: [
      ItemVocal(
        nombre: "Armadillo",
        imagen: "🦫",
        vocal: "A",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      ),
      ItemVocal(
        nombre: "Arcoíris",
        imagen: "🌈",
        vocal: "A",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.medio,
      ),
      ItemVocal(
        nombre: "Erizo",
        imagen: "🦔",
        vocal: "E",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      ),
      ItemVocal(
        nombre: "Impala",
        imagen: "🦌",
        vocal: "I",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      ),
      ItemVocal(
        nombre: "Ornitorrinco",
        imagen: "🦫",
        vocal: "O",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      ),
      ItemVocal(
        nombre: "Unicornio",
        imagen: "🦄",
        vocal: "U",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.medio,
      ),
      ItemVocal(
        nombre: "Ancla",
        imagen: "⚓",
        vocal: "A",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.medio,
      ),
    ],
    NivelDificultad.dificil: [
      ItemVocal(
        nombre: "Aguacate",
        imagen: "🥑",
        vocal: "A",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.dificil,
      ),
      ItemVocal(
        nombre: "Escorpión",
        imagen: "🦂",
        vocal: "E",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.dificil,
      ),
      ItemVocal(
        nombre: "Instrumento",
        imagen: "🎺",
        vocal: "I",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.dificil,
      ),
      ItemVocal(
        nombre: "Obelisco",
        imagen: "🏛️",
        vocal: "O",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.dificil,
      ),
      ItemVocal(
        nombre: "Urogallo",
        imagen: "🐦",
        vocal: "U",
        tipo: TipoItem.animal,
        dificultad: NivelDificultad.dificil,
      ),
      ItemVocal(
        nombre: "Árbitro",
        imagen: "🤽",
        vocal: "A",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.dificil,
      ),
      ItemVocal(
        nombre: "Énfasis",
        imagen: "❗",
        vocal: "E",
        tipo: TipoItem.objeto,
        dificultad: NivelDificultad.dificil,
      ),
    ],
  };

  static List<ItemVocal> getItemsPorDificultad(NivelDificultad dificultad) {
    return itemsPorDificultad[dificultad] ?? [];
  }

  // Preguntas por nivel - EXACTAMENTE como en React
  static Map<NivelDificultad, int> get preguntasPorNivel => {
    NivelDificultad.facil: 5,
    NivelDificultad.medio: 7,
    NivelDificultad.dificil: 10,
  };

  // Vocales disponibles por dificultad - EXACTAMENTE como en React
  static List<String> getVocalesDisponibles(NivelDificultad dificultad) {
    switch (dificultad) {
      case NivelDificultad.facil:
        return ["A", "E", "I", "O"];
      case NivelDificultad.medio:
      case NivelDificultad.dificil:
        return ["A", "E", "I", "O", "U"];
    }
  }
}
