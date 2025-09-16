import 'package:flutter/material.dart';

class CuentoGatoConBotasScreen extends StatelessWidget {
  const CuentoGatoConBotasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'El gato con botas',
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
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'Había una vez un molinero muy pobre que vivía en una pequeña aldea. Cuando murió, solo dejó a sus tres hijos: un molino, un burro y un gato. El hijo mayor se quedó con el molino, el segundo con el burro, y el menor solo recibió el gato.',
                heroTag: 'gato_con_botas',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El hijo menor estaba muy triste. "¿Qué voy a hacer con un gato?", pensó. "No puedo comerlo ni venderlo por dinero." Pero el gato, que era muy inteligente, le dijo: "No te preocupes, amo. Dame un par de botas y un saco, y te haré rico."',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El joven, aunque dudaba, le dio al gato un par de botas y un saco. El gato se puso las botas y salió corriendo al bosque. Allí encontró un conejo y lo metió en el saco. Luego fue al palacio del rey.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    '"Señor Rey", dijo el gato con una reverencia, "mi amo, el Marqués de Carabás, le envía este conejo como regalo." El rey se sorprendió mucho de ver un gato que hablaba y caminaba con botas, pero aceptó el regalo.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'Durante varios días, el gato llevó regalos al rey: perdices, codornices y otras aves que cazaba en el bosque. Siempre decía que eran de su amo, el Marqués de Carabás. El rey se acostumbró a recibir estos regalos.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'Un día, el gato escuchó que el rey iba a pasear por el río con su hija, la princesa. Corrió a casa y le dijo a su amo: "Amo, hoy vas a bañarte en el río. Cuando veas pasar al rey, grita: ¡Socorro! ¡Socorro! El Marqués de Carabás se está ahogando!"',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El joven hizo lo que el gato le dijo. Se metió en el río y empezó a gritar. El rey, al escuchar los gritos, ordenó a sus guardias que rescataran al Marqués de Carabás. Lo sacaron del agua y le dieron ropa nueva.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El rey invitó al Marqués de Carabás a subir a su carruaje. La princesa se enamoró inmediatamente del joven apuesto. Mientras tanto, el gato corrió por delante del carruaje y encontró a unos campesinos que segaban el trigo.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    '"Campesinos", les dijo el gato, "cuando pase el rey, deben decirle que estos campos pertenecen al Marqués de Carabás. Si no lo hacen, los haré picadillo." Los campesinos, asustados, prometieron hacerlo.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'Cuando el carruaje pasó, los campesinos gritaron: "¡Viva el Marqués de Carabás!" El rey se sorprendió al ver que su nuevo amigo era dueño de tantas tierras. El gato siguió corriendo y encontró un castillo enorme.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El castillo pertenecía a un ogro muy rico y poderoso. El gato entró y le dijo al ogro: "He oído que puedes transformarte en cualquier animal. ¿Es cierto?" El ogro, orgulloso, dijo: "¡Por supuesto! Puedo convertirme en león."',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El ogro se transformó en un león rugiente. El gato, asustado, saltó al techo. "¡Impresionante!", dijo. "Pero ¿puedes convertirte en algo más pequeño, como un ratón?" El ogro se rió y se transformó en un ratón.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'En ese momento, el gato saltó sobre el ratón y se lo comió de un solo bocado. Así se convirtió en el dueño del castillo. Cuando llegó el carruaje del rey, el gato salió a recibirlos.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    '"Bienvenidos al castillo del Marqués de Carabás", dijo el gato. El rey quedó impresionado con la riqueza y belleza del castillo. Inmediatamente ofreció la mano de su hija al Marqués de Carabás.',
              ),
              _CuentoPage(
                image:
                    'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
                texto:
                    'El joven se casó con la princesa y vivió feliz en el castillo. El gato se convirtió en un gran señor y nunca más tuvo que cazar ratones. Juntos vivieron muchas aventuras y fueron felices para siempre.',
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
