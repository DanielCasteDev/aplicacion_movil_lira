import 'package:flutter/material.dart';
import '../stories/cuento_gato_con_botas.dart';
import '../stories/cuento_caperucita_roja.dart';
import '../stories/cuento_tres_cerditos.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    final List<_Book> books = [
      _Book(
        title: 'El gato con botas',
        image:
            'https://www.cinemascomics.com/wp-content/uploads/2011/11/El-gato-con-botas.jpg',
        color: Colors.orange.shade100,
        cuentoScreen: const CuentoGatoConBotasScreen(),
        heroTag: 'gato_con_botas',
      ),
      _Book(
        title: 'Caperucita Roja',
        image:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGxCCQsG-8nxVTrR8DeVcASAJjLGQBUiuMHg&s',
        color: Colors.amber.shade100,
        cuentoScreen: const CuentoCaperucitaRojaScreen(),
        heroTag: 'caperucita_roja',
      ),
      _Book(
        title: 'Los tres cerditos',
        image:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRdyDA7_phA4Sn7oBpsbT6QNYG1KqmCQuScQ&s',
        color: Colors.red.shade100,
        cuentoScreen: const CuentoTresCerditosScreen(),
        heroTag: 'tres_cerditos',
      ),
      _Book(
        title: 'La liebre y la tortuga',
        image:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTUsqn4kdUrN1Wbb5_Ii6YvFZ34HG9dqri3eg&s',
        color: Colors.green.shade100,
        cuentoScreen: null,
        heroTag: 'liebre_tortuga',
      ),
      _Book(
        title: 'Hansel y Gretel',
        image:
            'https://www.conmishijos.com/assets/posts/2000/2353-hansel-y-gretel-cuento-clasico-para-leer-a-los-ninos.jpg',
        color: Colors.blue.shade100,
        cuentoScreen: null,
        heroTag: 'hansel_gretel',
      ),
      _Book(
        title: 'El patito feo',
        image:
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ0fC6qgnMimwRkTFCu73rbFLcvQZjKxVNujw&s',
        color: Colors.purple.shade100,
        cuentoScreen: null,
        heroTag: 'patito_feo',
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Biblioteca',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.06,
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
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.06),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: screenHeight * 0.01),
                // Barra de búsqueda
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).shadowColor.withOpacity(0.08),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar cuento...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Colors.orange.shade400,
                      ),
                      filled: false,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: TextStyle(fontSize: screenWidth * 0.048),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: screenWidth * 0.05,
                    mainAxisSpacing: screenHeight * 0.025,
                    childAspectRatio: 0.68,
                    children:
                        books.map((book) {
                          return _BookCard(
                            book: book,
                            screenWidth: screenWidth,
                          );
                        }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Book {
  final String title;
  final String image;
  final Color color;
  final Widget? cuentoScreen;
  final String heroTag;

  _Book({
    required this.title,
    required this.image,
    required this.color,
    this.cuentoScreen,
    required this.heroTag,
  });
}

class _BookCard extends StatelessWidget {
  final _Book book;
  final double screenWidth;

  const _BookCard({required this.book, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    final bool isComingSoon = book.cuentoScreen == null;
    return Stack(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            if (book.cuentoScreen != null) {
              Navigator.of(context).push(
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 700),
                  pageBuilder:
                      (context, animation, secondaryAnimation) =>
                          FadeTransition(
                            opacity: animation,
                            child: book.cuentoScreen!,
                          ),
                ),
              );
            } else {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      backgroundColor: Colors.orange.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      title: Text(
                        book.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontWeight: FontWeight.bold,
                          fontSize: screenWidth * 0.06,
                        ),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              book.image,
                              height: screenWidth * 0.38,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) => Icon(
                                    Icons.menu_book_rounded,
                                    size: screenWidth * 0.22,
                                    color: Colors.orange.shade200,
                                  ),
                            ),
                          ),
                          SizedBox(height: 18),
                          Text(
                            '¡Próximamente podrás leer este cuento aquí!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cerrar',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
                      ],
                    ),
              );
            }
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.13),
                  blurRadius: 10,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Hero(
                    tag: book.heroTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        book.image,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => Icon(
                              Icons.menu_book_rounded,
                              size: screenWidth * 0.18,
                              color: Colors.orange.shade200,
                            ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    book.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: screenWidth * 0.048,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (isComingSoon)
          Positioned(
            top: 12,
            right: 0,
            left: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade400.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.shade200.withOpacity(0.3),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  'Próximamente',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.035,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
