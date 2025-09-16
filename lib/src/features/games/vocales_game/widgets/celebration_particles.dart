import 'dart:math';
import 'package:flutter/material.dart';

class CelebrationParticles extends StatefulWidget {
  final bool isVisible;
  final double screenWidth;
  final double screenHeight;

  const CelebrationParticles({
    super.key,
    required this.isVisible,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  _CelebrationParticlesState createState() => _CelebrationParticlesState();
}

class _CelebrationParticlesState extends State<CelebrationParticles>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<ParticleData> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );
    _generateParticles();
  }

  void _generateParticles() {
    final random = Random();
    _particles = List.generate(15, (index) {
      return ParticleData(
        x: random.nextDouble() * widget.screenWidth,
        y: random.nextDouble() * widget.screenHeight,
        emoji: ['✨', '🌟', '⭐', '🎉'][random.nextInt(4)],
        rotation: random.nextDouble() * 2 * pi,
        scale: 0.5 + random.nextDouble() * 0.5,
        velocity: 50 + random.nextDouble() * 100,
      );
    });
  }

  @override
  void didUpdateWidget(CelebrationParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _controller.forward();
    } else if (!widget.isVisible && oldWidget.isVisible) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children:
                  _particles.map((particle) {
                    final progress = _controller.value;
                    final yOffset = particle.velocity * progress;
                    final opacity = 1.0 - progress;
                    final scale = particle.scale * (1.0 - progress * 0.5);

                    return Positioned(
                      left: particle.x,
                      top: particle.y - yOffset,
                      child: Transform.scale(
                        scale: scale,
                        child: Transform.rotate(
                          angle: particle.rotation * progress,
                          child: Opacity(
                            opacity: opacity,
                            child: Text(
                              particle.emoji,
                              style: TextStyle(
                                fontSize: widget.screenWidth * 0.06,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            );
          },
        ),
      ),
    );
  }
}

class ParticleData {
  final double x;
  final double y;
  final String emoji;
  final double rotation;
  final double scale;
  final double velocity;

  ParticleData({
    required this.x,
    required this.y,
    required this.emoji,
    required this.rotation,
    required this.scale,
    required this.velocity,
  });
}
