class SilabaChallenge {
  final String palabraIncompleta;
  final String silabaCorrecta;
  final List<String> opciones;
  final String palabraCompleta;
  final int dificultad; // 1: fácil, 2: medio, 3: difícil

  SilabaChallenge({
    required this.palabraIncompleta,
    required this.silabaCorrecta,
    required this.opciones,
    required this.palabraCompleta,
    required this.dificultad,
  });

  static List<SilabaChallenge> challenges = [
    // Fácil
    SilabaChallenge(
      palabraIncompleta: 'CA_ÓN',
      silabaCorrecta: 'N',
      opciones: ['N', 'M', 'L'],
      palabraCompleta: 'CANÓN',
      dificultad: 1,
    ),
    SilabaChallenge(
      palabraIncompleta: 'PA_ERA',
      silabaCorrecta: 'L',
      opciones: ['L', 'N', 'R'],
      palabraCompleta: 'PALERA',
      dificultad: 1,
    ),
    SilabaChallenge(
      palabraIncompleta: 'CO_ER',
      silabaCorrecta: 'M',
      opciones: ['M', 'N', 'L'],
      palabraCompleta: 'COMER',
      dificultad: 1,
    ),
    SilabaChallenge(
      palabraIncompleta: 'PE_A',
      silabaCorrecta: 'L',
      opciones: ['L', 'N', 'R'],
      palabraCompleta: 'PELA',
      dificultad: 1,
    ),
    SilabaChallenge(
      palabraIncompleta: 'SO_A',
      silabaCorrecta: 'P',
      opciones: ['P', 'L', 'N'],
      palabraCompleta: 'SOPA',
      dificultad: 1,
    ),
    // Medio
    SilabaChallenge(
      palabraIncompleta: 'CA_EROLA',
      silabaCorrecta: 'Z',
      opciones: ['Z', 'S', 'L'],
      palabraCompleta: 'CAZEROLA',
      dificultad: 2,
    ),
    SilabaChallenge(
      palabraIncompleta: 'MO_ILA',
      silabaCorrecta: 'C',
      opciones: ['C', 'S', 'L'],
      palabraCompleta: 'MOCHILA',
      dificultad: 2,
    ),
    SilabaChallenge(
      palabraIncompleta: 'PA_UELO',
      silabaCorrecta: 'Ñ',
      opciones: ['Ñ', 'N', 'L'],
      palabraCompleta: 'PAÑUELO',
      dificultad: 2,
    ),
    SilabaChallenge(
      palabraIncompleta: 'CA_ETA',
      silabaCorrecta: 'R',
      opciones: ['R', 'L', 'N'],
      palabraCompleta: 'CARETA',
      dificultad: 2,
    ),
    SilabaChallenge(
      palabraIncompleta: 'BO_ETO',
      silabaCorrecta: 'L',
      opciones: ['L', 'N', 'R'],
      palabraCompleta: 'BOLETO',
      dificultad: 2,
    ),
    // Difícil
    SilabaChallenge(
      palabraIncompleta: 'A_ULLA',
      silabaCorrecta: 'R',
      opciones: ['R', 'L', 'N'],
      palabraCompleta: 'ARULLA',
      dificultad: 3,
    ),
    SilabaChallenge(
      palabraIncompleta: 'IN_ERNO',
      silabaCorrecta: 'V',
      opciones: ['V', 'B', 'L'],
      palabraCompleta: 'INVERNO',
      dificultad: 3,
    ),
    SilabaChallenge(
      palabraIncompleta: 'SUB_URACIÓN',
      silabaCorrecta: 'T',
      opciones: ['T', 'D', 'L'],
      palabraCompleta: 'SUBTURACIÓN',
      dificultad: 3,
    ),
    SilabaChallenge(
      palabraIncompleta: 'CON_UGO',
      silabaCorrecta: 'J',
      opciones: ['J', 'G', 'L'],
      palabraCompleta: 'CONJUGO',
      dificultad: 3,
    ),
    SilabaChallenge(
      palabraIncompleta: 'EX_AGERAR',
      silabaCorrecta: 'A',
      opciones: ['A', 'E', 'I'],
      palabraCompleta: 'EXAGERAR',
      dificultad: 3,
    ),
  ];

  static List<SilabaChallenge> getByDificultad(int dificultad) {
    return challenges.where((c) => c.dificultad == dificultad).toList();
  }
}
