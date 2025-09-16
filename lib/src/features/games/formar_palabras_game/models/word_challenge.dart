class WordChallenge {
  final String word;
  final String image;
  final List<String> letters;
  final String hint;
  final Dificultad dificultad;

  const WordChallenge({
    required this.word,
    required this.image,
    required this.letters,
    required this.hint,
    required this.dificultad,
  });
}

enum Dificultad { facil, medio, dificil }

class WordChallenges {
  static const List<WordChallenge> challenges = [
    // Fácil
    WordChallenge(
      word: "SOL",
      image:
          "https://images.unsplash.com/photo-1611224923853-80b023f02d71?w=400&h=400&fit=crop",
      letters: ["S", "O", "L", "N", "T", "R"],
      hint: "Nos da luz y calor durante el día",
      dificultad: Dificultad.facil,
    ),
    WordChallenge(
      word: "PAN",
      image:
          "https://cdn.pixabay.com/photo/2014/07/22/09/59/bread-399286_640.jpg",
      letters: ["P", "A", "N", "M", "O", "L"],
      hint: "Alimento que se hornea y es básico en la dieta",
      dificultad: Dificultad.facil,
    ),
    WordChallenge(
      word: "LUZ",
      image:
          "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=400&fit=crop",
      letters: ["L", "U", "Z", "D", "A", "S"],
      hint: "Lo que enciendes cuando está oscuro",
      dificultad: Dificultad.facil,
    ),
    WordChallenge(
      word: "MAR",
      image:
          "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400&h=400&fit=crop",
      letters: ["M", "A", "R", "L", "T", "S"],
      hint: "Gran extensión de agua salada",
      dificultad: Dificultad.facil,
    ),
    // Medio
    WordChallenge(
      word: "MESA",
      image:
          "https://img.freepik.com/vector-premium/dibujos-animados-mesa_119631-412.jpg",
      letters: ["M", "E", "S", "A", "L", "T", "O"],
      hint: "Mueble con patas donde comes o trabajas",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "FLOR",
      image:
          "https://img.freepik.com/foto-gratis/primer-disparo-flor-morada_181624-25863.jpg",
      letters: ["F", "L", "O", "R", "P", "D", "S"],
      hint: "Crece en el jardín y huele bien",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "GATO",
      image:
          "https://img.freepik.com/vector-gratis/personaje-dibujos-animados-gatito-ojos-dulces_1308-135596.jpg",
      letters: ["G", "A", "T", "O", "C", "M", "P"],
      hint: "Animal doméstico que maúlla",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "CASA",
      image:
          "https://images.pexels.com/photos/106399/pexels-photo-106399.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=500",
      letters: ["C", "A", "S", "A", "L", "M", "T"],
      hint: "Lugar donde vives con tu familia",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "RÍO",
      image:
          "https://media.istockphoto.com/id/1337232523/es/foto/vista-de-%C3%A1ngulo-alto-de-un-lago-y-un-bosque.jpg?s=612x612&w=0&k=20&c=qjJVeU0aGSTZnoeNB7EoJr7lmQhZPoez9kCuXMx3vr8=",
      letters: ["R", "Í", "O", "M", "N", "L"],
      hint: "Corriente de agua que fluye",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "SILLA",
      image: "https://reimse.mx/wp-content/uploads/2019/08/TMH67-2-800X800.jpg",
      letters: ["S", "I", "L", "L", "A", "M", "T"],
      hint: "Mueble con respaldo para sentarse",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "NUBE",
      image:
          "https://services.meteored.com/img/article/-por-que-las-nubes-no-se-caen--7332-1_1280.jpg",
      letters: ["N", "U", "B", "E", "C", "T", "R"],
      hint: "Flotan en el cielo y pueden traer lluvia",
      dificultad: Dificultad.medio,
    ),
    WordChallenge(
      word: "PATO",
      image:
          "https://media.istockphoto.com/id/464988959/es/foto/%C3%A1nade-real-con-trazado-de-recorte.jpg?s=612x612&w=0&k=20&c=PAIRHbQK8O5urZ33f94YIMegMvOHEPH0lhwgup57nCA=",
      letters: ["P", "A", "T", "O", "L", "M", "N"],
      hint: "Ave acuática que hace 'cuac'",
      dificultad: Dificultad.medio,
    ),
    // Difícil
    WordChallenge(
      word: "VENTANA",
      image:
          "https://static8.depositphotos.com/1041088/887/i/450/depositphotos_8877408-stock-photo-open-window-to-the-back.jpg",
      letters: ["V", "E", "N", "T", "A", "N", "A", "M"],
      hint: "Abertura en la pared para ver afuera",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "JARDÍN",
      image: "https://collectionworld.net/modules/ph_simpleblog/covers/281.jpg",
      letters: ["J", "A", "R", "D", "Í", "N", "P", "L", "O"],
      hint: "Espacio con plantas y flores alrededor de una casa",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "TIGRE",
      image:
          "https://media.istockphoto.com/id/1218694103/es/foto/tigre-real-aislado-en-el-trazado-de-recorte-de-fondo-blanco-incluido-el-tigre-est%C3%A1-mirando-a.jpg?s=612x612&w=0&k=20&c=1KEmnWLMs670FqXaSlB6PhGIIxgdCbuycRq3Qv1slvs=",
      letters: ["T", "I", "G", "R", "E", "A", "L", "O", "N"],
      hint: "Felino grande con rayas negras",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "ESCUELA",
      image:
          "https://static6.depositphotos.com/1005738/610/v/450/depositphotos_6105444-stock-illustration-back-to-school-time.jpg",
      letters: ["E", "S", "C", "U", "E", "L", "A", "D", "O"],
      hint: "Lugar donde los niños van a aprender",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "MONTAÑA",
      image:
          "https://cdn0.geoenciclopedia.com/es/posts/8/0/0/montanas_8_orig.jpg",
      letters: ["M", "O", "N", "T", "A", "Ñ", "A", "L"],
      hint: "Elevación natural del terreno",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "AVIÓN",
      image:
          "https://upload.wikimedia.org/wikipedia/commons/e/e0/Air_india_b747-400_vt-esn_arp.jpg",
      letters: ["A", "V", "I", "Ó", "N", "M", "P", "L", "T"],
      hint: "Vehículo que vuela por los aires",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "PLANETA",
      image:
          "https://static.nationalgeographic.es/files/styles/image_3200/public/940.jpg?w=1900&h=1427",
      letters: ["P", "L", "A", "N", "E", "T", "A", "M"],
      hint: "Cuerpo celeste que gira alrededor de una estrella",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "LIBRO",
      image:
          "https://cdn.pixabay.com/photo/2015/1https://resizer.glanacion.com/resizer/v2/credito-QS3KNYFVIFHPJLNBGX45PZCZSM.jpg?auth=50f38491ae3193337eeec020a127bcabf02e8cf5fade7ed15dd8923181e7d2a1&width=768&quality=70&smart=false",
      letters: ["L", "I", "B", "R", "O", "P", "A", "D"],
      hint: "Contiene páginas con historias o conocimientos",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "CIELO",
      image:
          "https://www.shutterstock.com/image-photo/awesome-sunset-soft-pink-clouds-600nw-2537293181.jpg",
      letters: ["C", "I", "E", "L", "O", "N", "B", "T"],
      hint: "Lo que ves cuando miras hacia arriba en un día despejado",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "ÁRBOL",
      image:
          "https://upload.wikimedia.org/wikipedia/commons/0/03/Eiche_bei_Graditz.jpg",
      letters: ["Á", "R", "B", "O", "L", "M", "N", "S"],
      hint: "Planta grande con tronco y ramas",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "FUEGO",
      image:
          "https://i.pinimg.com/736x/1c/ee/b6/1ceeb6c650802b171763c969bc3a9a79.jpg",
      letters: ["F", "U", "E", "G", "O", "P", "L", "T"],
      hint: "Produce calor y luz cuando algo se quema",
      dificultad: Dificultad.dificil,
    ),
    WordChallenge(
      word: "PUERTA",
      image:
          "https://cdn.finstral.com/images/content/1256588_53695_5_C_900_900_0_204734610/finstral-5.jpg",
      letters: ["P", "U", "E", "R", "T", "A", "L", "M"],
      hint: "Entrada o salida de una habitación o edificio",
      dificultad: Dificultad.dificil,
    ),
  ];

  static List<WordChallenge> getByDificultad(Dificultad dificultad) {
    return challenges.where((c) => c.dificultad == dificultad).toList();
  }
}
