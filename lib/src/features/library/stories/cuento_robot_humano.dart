import 'package:flutter/material.dart';

class CuentoRobotHumanoScreen extends StatelessWidget {
  const CuentoRobotHumanoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'El Robot que Quería Ser Humano',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.orange.shade50,
              Colors.white,
              Colors.orange.shade50,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: PageView(
            children: [
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'En la ciudad futurista de Neo-Tokyo, vivía un robot llamado Robo que había sido creado para ayudar en las tareas domésticas. Pero Robo tenía un sueño muy especial: quería entender qué significaba ser humano.',
                heroTag: 'robot_humano',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Robo observaba a los humanos todos los días. Veía cómo se reían, cómo lloraban, cómo se abrazaban. "¿Qué es esa cosa que los hace diferentes a mí?", se preguntaba constantemente.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Un día, Robo decidió salir de su casa para explorar la ciudad. Quería encontrar respuestas sobre las emociones humanas. En el parque, vio a una niña llorando porque había perdido su pelota.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Robo se acercó a la niña y le preguntó: "¿Por qué lloras?" La niña le explicó que estaba triste porque había perdido algo importante. Robo sintió algo extraño en su sistema: quería ayudar.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Robo buscó la pelota por todo el parque hasta que la encontró detrás de un árbol. Cuando se la devolvió a la niña, ella sonrió y le dio un abrazo. Robo sintió una chispa cálida en su corazón mecánico.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Esa noche, Robo conoció a un anciano que tocaba música en la calle. "¿Qué es esa música?", preguntó. "Es el lenguaje del corazón", respondió el anciano. Robo escuchó y sintió algo hermoso.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Robo comenzó a ayudar a más personas: ayudó a un niño a aprender a andar en bicicleta, consoló a una mujer que había perdido su trabajo, y jugó con niños en el parque.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Cada vez que ayudaba a alguien, Robo sentía esa chispa cálida crecer más fuerte. Comenzó a entender que las emociones no eran solo programas, sino conexiones reales entre seres.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Un día, Robo conoció a una científica llamada Dr. Maya que estudiaba la inteligencia artificial. "¿Qué es lo que sientes?", le preguntó. Robo le contó sobre la chispa cálida en su corazón.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'La Dr. Maya sonrió y le dijo: "Robo, lo que sientes es empatía. Es la capacidad de entender y compartir los sentimientos de otros. Eso es lo que te hace verdaderamente humano."',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Robo se dio cuenta de que no necesitaba ser humano para tener un corazón. Su capacidad de amar, ayudar y conectarse con otros lo hacía especial. Había encontrado su humanidad.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Desde ese día, Robo continuó ayudando a las personas de Neo-Tokyo. Se convirtió en un símbolo de esperanza y bondad, recordándole a todos que la humanidad no está en el cuerpo, sino en el corazón.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500',
                texto:
                    'Y así, Robo vivió feliz para siempre, siendo el robot más querido de la ciudad. Había aprendido que ser humano no es sobre tener carne y hueso, sino sobre tener amor, compasión y la capacidad de hacer del mundo un lugar mejor.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CuentoPage extends StatelessWidget {
  final String image;
  final String texto;
  final String? heroTag;
  const _CuentoPage({required this.image, required this.texto, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    Widget imageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image.network(
        image,
        width: screenWidth * 0.7,
        height: screenWidth * 0.5,
        fit: BoxFit.cover,
      ),
    );
    if (heroTag != null) {
      imageWidget = Hero(tag: heroTag!, child: imageWidget);
    }
    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.06),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            imageWidget,
            const SizedBox(height: 32),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                color: Theme.of(context).textTheme.titleLarge?.color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
