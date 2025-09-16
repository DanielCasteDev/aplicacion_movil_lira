import 'package:flutter/material.dart';

class CuentoTresCerditosScreen extends StatelessWidget {
  const CuentoTresCerditosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Los tres cerditos',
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
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'Había una vez tres cerditos hermanos que vivían con su madre en una pequeña granja. Cuando crecieron, su madre les dijo: "Es hora de que construyan sus propias casas y vivan independientes."',
                heroTag: 'tres_cerditos',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El cerdito menor, que era muy perezoso, decidió construir su casa rápidamente. "Solo necesito paja", pensó. "Será fácil y rápido." En pocas horas tenía su casa terminada y se fue a jugar.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El cerdito mediano, que era un poco más trabajador, decidió construir su casa con madera. "La madera es más fuerte que la paja", pensó. "Y no me tomará tanto tiempo." Construyó su casa en un día.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El cerdito mayor, que era muy sabio y trabajador, decidió construir su casa con ladrillos. "Los ladrillos son los más fuertes", pensó. "Aunque me tome más tiempo, será la casa más segura."',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'Mientras el cerdito mayor trabajaba día y noche construyendo su casa de ladrillos, sus hermanos se burlaban de él. "¿Por qué trabajas tanto?", le decían. "¡Ven a jugar con nosotros!"',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'Finalmente, el cerdito mayor terminó su casa de ladrillos. Era hermosa, sólida y muy segura. Sus hermanos admiraban su trabajo, pero seguían pensando que había trabajado demasiado.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'Un día, apareció un lobo malvado y hambriento en el bosque. Vio las tres casas y decidió comerse a los cerditos. Primero fue a la casa de paja del cerdito menor.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    '"¡Ábreme la puerta!", rugió el lobo. "¡Soplaré y soplaré y derribaré tu casa!" El cerdito menor, muy asustado, respondió: "¡No, no, no! ¡Por los pelos de mi barbilla!"',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo sopló y sopló con toda su fuerza. La casa de paja se derrumbó fácilmente. El cerdito menor corrió tan rápido como pudo hacia la casa de madera de su hermano mediano.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo siguió a los dos cerditos hasta la casa de madera. "¡Ábreme la puerta!", rugió de nuevo. "¡Soplaré y soplaré y derribaré tu casa!" Los cerditos respondieron: "¡No, no, no! ¡Por los pelos de nuestras barbillas!"',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo sopló y sopló con más fuerza que antes. La casa de madera también se derrumbó. Los dos cerditos corrieron hacia la casa de ladrillos de su hermano mayor.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo llegó a la casa de ladrillos. "¡Ábreme la puerta!", rugió furiosamente. "¡Soplaré y soplaré y derribaré tu casa!" Los tres cerditos respondieron: "¡No, no, no! ¡Por los pelos de nuestras barbillas!"',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo sopló y sopló con toda su fuerza. Sopló una vez, dos veces, tres veces... pero la casa de ladrillos no se movió. Estaba construida tan bien que ni siquiera se tambaleó.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo, frustrado y cansado, decidió entrar por la chimenea. Pero el cerdito mayor había puesto una olla de agua hirviendo en la chimenea. El lobo cayó directamente en el agua caliente.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'El lobo salió corriendo de la casa, aullando de dolor. "¡Nunca más volveré!", gritó mientras huía por el bosque. Los tres cerditos se abrazaron felices y agradecidos.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
                texto:
                    'Los cerditos menores aprendieron una valiosa lección: el trabajo duro y la paciencia siempre valen la pena. Desde ese día, los tres cerditos vivieron felices y seguros en la casa de ladrillos.',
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
