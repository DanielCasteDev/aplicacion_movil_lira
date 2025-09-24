import 'package:flutter/material.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    final List<_Achievement> achievements = [
      _Achievement(
        icon: Icons.star_rounded,
        title: '¡Completaste 5 juegos de vocales!',
        subtitle: 'Hace 1 hora',
        color: Colors.orange.shade400,
        emoji: '⭐',
      ),
      _Achievement(
        icon: Icons.book_rounded,
        title: 'Leíste el cuento "La Princesa Astronauta"',
        subtitle: 'Hoy por la mañana',
        color: Colors.amber.shade600,
        emoji: '📚',
      ),
      _Achievement(
        icon: Icons.emoji_events_rounded,
        title: '¡Nuevo récord en rompecabezas!',
        subtitle: 'Ayer',
        color: Colors.deepOrange.shade400,
        emoji: '🏆',
      ),
      _Achievement(
        icon: Icons.music_note_rounded,
        title: '¡Aprendiste todas las vocales!',
        subtitle: 'Hace 2 días',
        color: Colors.red.shade400,
        emoji: '🎵',
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: Theme.of(context).iconTheme.color,
            size: screenWidth * 0.07,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tus Logros',
          style: TextStyle(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.06,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.03),
            Text(
              '¡Sigue aprendiendo y desbloquea más logros!',
              style: TextStyle(
                color: Theme.of(context).textTheme.titleMedium?.color,
                fontWeight: FontWeight.w600,
                fontSize: screenWidth * 0.045,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.03),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: achievements.length,
                separatorBuilder:
                    (_, __) => SizedBox(height: screenHeight * 0.025),
                itemBuilder: (context, index) {
                  final achievement = achievements[index];
                  return _AchievementCard(
                    achievement: achievement,
                    screenWidth: screenWidth,
                  );
                },
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.03),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                icon: Icon(Icons.home_rounded, size: screenWidth * 0.06),
                label: Text(
                  'Volver al inicio',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Achievement {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String emoji;

  _Achievement({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.emoji,
  });
}

class _AchievementCard extends StatelessWidget {
  final _Achievement achievement;
  final double screenWidth;

  const _AchievementCard({
    required this.achievement,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: achievement.color.withOpacity(0.15),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: achievement.color.withOpacity(0.18),
          width: 2,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: screenWidth * 0.13,
          height: screenWidth * 0.13,
          decoration: BoxDecoration(
            color: achievement.color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              achievement.emoji,
              style: TextStyle(fontSize: screenWidth * 0.07),
            ),
          ),
        ),
        title: Text(
          achievement.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.042,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        subtitle: Text(
          achievement.subtitle,
          style: TextStyle(
            fontSize: screenWidth * 0.032,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        trailing: Icon(
          achievement.icon,
          color: achievement.color,
          size: screenWidth * 0.07,
        ),
      ),
    );
  }
}
