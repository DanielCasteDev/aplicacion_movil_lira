import 'package:flutter/material.dart';

class CuentoCaperucitaRojaScreen extends StatelessWidget {
  const CuentoCaperucitaRojaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Caperucita Roja',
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
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Había una vez una niña muy dulce llamada Caperucita Roja. Vivía en una pequeña casa cerca del bosque con su madre. Su abuelita vivía al otro lado del bosque, en una casita con techo rojo.',
                heroTag: 'caperucita_roja',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Un día, la madre de Caperucita le preparó una canasta con pan, mantequilla y una botella de leche. "Llévale esto a tu abuelita", le dijo. "Ella está enferma y esto la hará sentir mejor."',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Caperucita se puso su capa roja favorita y salió hacia el bosque. Su madre le advirtió: "No te alejes del camino y no hables con extraños." Caperucita prometió ser cuidadosa.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Mientras caminaba por el bosque, Caperucita se detuvo a recoger flores para su abuelita. Las margaritas, los girasoles y las rosas silvestres llenaban el camino de colores hermosos.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'De repente, apareció un lobo grande y peludo. "¿Adónde vas, niña bonita?", preguntó el lobo con una sonrisa falsa. Caperucita, sin sospechar nada, le contó que iba a visitar a su abuelita.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'El lobo pensó: "¡Qué deliciosa comida serán la abuelita y la niña!" Y corrió por el camino más corto hacia la casa de la abuelita. Llegó antes que Caperucita y tocó la puerta.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    '"¿Quién es?", preguntó la abuelita desde su cama. "Soy Caperucita Roja", dijo el lobo imitando la voz de la niña. "Tengo pan, mantequilla y leche para ti."',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'La abuelita abrió la puerta y el lobo saltó sobre ella. Se la tragó de un solo bocado. Luego se puso la camisola y el gorro de la abuelita y se metió en su cama.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Poco después, Caperucita llegó a la casa. Tocó la puerta y el lobo dijo con voz falsa: "Entra, querida. La puerta está abierta." Caperucita entró y vio a su "abuelita" en la cama.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    '"¡Abuelita, qué ojos tan grandes tienes!", dijo Caperucita. "Son para verte mejor", respondió el lobo. "¡Abuelita, qué orejas tan grandes tienes!", "Son para oírte mejor."',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    '"¡Abuelita, qué boca tan grande tienes!", exclamó Caperucita. "¡Es para comerte mejor!", rugió el lobo y saltó de la cama. Caperucita gritó y corrió hacia la puerta.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Afortunadamente, un leñador que estaba cortando leña cerca escuchó los gritos. Corrió hacia la casa con su hacha. El lobo, al ver al leñador, se asustó y salió corriendo por la ventana.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'El leñador abrió la barriga del lobo con su hacha y sacó a la abuelita, que estaba viva pero muy asustada. Caperucita corrió a buscar piedras grandes para llenar la barriga del lobo.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Cuando el lobo despertó, se sintió muy pesado por las piedras y no pudo moverse. Nunca más volvió a molestar a Caperucita y su abuelita. Desde ese día, Caperucita siempre siguió el consejo de su madre.',
              ),
              _CuentoPage(
                image:
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
                texto:
                    'Caperucita y su abuelita vivieron felices para siempre. La abuelita se recuperó completamente y juntas disfrutaban de las visitas en la casita del bosque. ¡Y colorín colorado, este cuento se ha acabado!',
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
