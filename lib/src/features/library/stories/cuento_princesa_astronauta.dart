import 'package:flutter/material.dart';

class CuentoPrincesaAstronautaScreen extends StatelessWidget {
  const CuentoPrincesaAstronautaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'La Princesa Astronauta',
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
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'En el planeta Estrella Dorada, vivía una princesa llamada Luna que soñaba con explorar el espacio. A diferencia de otras princesas que esperaban príncipes, Luna quería ser astronauta y descubrir nuevos mundos entre las estrellas.',
                heroTag: 'princesa_astronauta',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Sus padres, el Rey y la Reina, no entendían su pasión. "Las princesas deben quedarse en el palacio", le decían. Pero Luna tenía un plan secreto: había estado estudiando astronomía y construyendo su propia nave espacial.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Una noche, Luna terminó su nave espacial en secreto. Era pequeña pero perfecta, con alas que brillaban como las estrellas. Decidió que era hora de cumplir su sueño y despegó hacia el espacio.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Al llegar al espacio, Luna descubrió un planeta desconocido lleno de cristales brillantes. Al aterrizar, conoció a los habitantes: seres de luz que se comunicaban con música y bailes.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Los seres de luz le explicaron que su planeta estaba en peligro. Una nube oscura se acercaba y amenazaba con apagar todas las luces. Luna decidió ayudarlos a encontrar una solución.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Luna exploró el planeta y encontró una montaña de cristales especiales que brillaban más que las estrellas. "¡Estos cristales pueden crear un escudo de luz!", exclamó emocionada.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Con la ayuda de los seres de luz, Luna construyó un dispositivo que usaba los cristales para crear un escudo protector alrededor del planeta. La nube oscura no pudo penetrar la barrera de luz.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Los seres de luz celebraron a Luna como su heroína. Le regalaron un cristal especial que brillaba con todos los colores del arcoíris. "Este cristal te ayudará en tus futuras aventuras", le dijeron.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Luna regresó a su planeta con el cristal mágico. Sus padres, al ver su nave espacial y escuchar sus aventuras, finalmente entendieron que su hija era especial y la apoyaron en sus sueños.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'El Rey construyó un observatorio espacial para Luna donde podía estudiar las estrellas y preparar nuevas misiones. Se convirtió en la primera princesa astronauta del reino.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Luna continuó explorando el espacio, descubriendo nuevos planetas y ayudando a civilizaciones en peligro. Su cristal mágico brillaba cada vez más fuerte con cada aventura.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Pronto, otros niños del reino comenzaron a soñar con ser astronautas como Luna. Ella les enseñó que los sueños no tienen límites y que cualquiera puede ser lo que quiera ser.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1446776877081-d282a0f896e2?w=500',
                texto:
                    'Y así, Luna vivió feliz explorando el universo, siendo la princesa más aventurera de todos los tiempos. Su historia inspiró a generaciones de niños a seguir sus sueños, sin importar qué tan grandes fueran.',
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
