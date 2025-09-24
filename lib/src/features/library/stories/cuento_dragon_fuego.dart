import 'package:flutter/material.dart';

class CuentoDragonFuegoScreen extends StatelessWidget {
  const CuentoDragonFuegoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'El Dragón que Perdió su Fuego',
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
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'En un reino muy lejano, vivía un dragón joven llamado Draco. Era diferente a los otros dragones porque había nacido sin la capacidad de escupir fuego. Sus escamas brillaban con todos los colores del arcoíris, pero no podía hacer lo que más deseaba: volar con llamas.',
                heroTag: 'dragon_fuego',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Los otros dragones se burlaban de Draco. "¡Un dragón sin fuego no es un verdadero dragón!", le decían. Draco se sentía muy triste y decidió buscar ayuda en el bosque encantado donde vivía una sabia lechuza llamada Luna.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Luna escuchó la historia de Draco con paciencia. "El fuego no viene de afuera, viene de adentro", le dijo misteriosamente. "Debes encontrar tu verdadero propósito y tu corazón se encenderá con una llama especial."',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Draco decidió ayudar a los animales del bosque. Primero rescató a un conejo que estaba atrapado en una zarza. Al hacerlo, sintió una pequeña chispa en su corazón, pero aún no era fuego.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Luego ayudó a un pájaro herido a volver a su nido. La chispa en su corazón creció un poco más. Draco comenzó a entender que ayudar a otros le hacía sentir algo especial.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Un día, Draco encontró a una familia de ratones que había perdido su hogar por una tormenta. Decidió construirles una nueva casa usando su aliento cálido para secar la madera.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Mientras soplaba suavemente para secar la madera, algo increíble sucedió. De su boca salieron pequeñas chispas doradas que iluminaron la casa de los ratones. ¡Había encontrado su fuego!',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Pero este no era un fuego común. Era un fuego especial que solo se encendía cuando Draco ayudaba a otros. Sus llamas eran suaves y cálidas, perfectas para calentar sin quemar.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Draco voló de regreso a su reino para mostrar su nuevo poder a los otros dragones. Al principio se rieron, pero cuando vieron cómo su fuego ayudaba a calentar a los animales del frío invierno, cambiaron de opinión.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Los otros dragones aprendieron que el verdadero poder no viene de la destrucción, sino de la bondad. Draco se convirtió en el dragón más respetado del reino, no por su fuerza, sino por su corazón.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Desde ese día, Draco usó su fuego especial para ayudar a todos los que lo necesitaban. Calentaba las casas en invierno, cocinaba para los animales hambrientos y iluminaba el camino para los viajeros perdidos.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'La lechuza Luna sonrió al ver cómo Draco había encontrado su verdadero propósito. "El fuego más poderoso es el que nace del amor y la compasión", le dijo. Draco había aprendido que ser diferente no era una debilidad, sino una fortaleza única.',
              ),
              _CuentoPage(
                image:
                    'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500',
                texto:
                    'Y así, Draco vivió feliz para siempre, siendo el dragón más querido del reino. Su fuego especial brillaba cada vez más fuerte con cada acto de bondad, recordándole que el verdadero poder viene del corazón.',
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
