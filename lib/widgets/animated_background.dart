/// Snake Duel - Animated Background Widget
/// 
/// Creates an animated background with floating particles and
/// gradient effects for visual depth on menu screens.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created particle effect background

import 'dart:math';
import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Animated background with floating particles
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
    
    _particles = List.generate(30, (_) => _createParticle());
  }

  Particle _createParticle() {
    return Particle(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      size: _random.nextDouble() * 4 + 1,
      speed: _random.nextDouble() * 0.0005 + 0.0002,
      color: [
        GameColors.neonGreen,
        GameColors.neonPink,
        GameColors.neonBlue,
      ][_random.nextInt(3)].withOpacity(_random.nextDouble() * 0.3 + 0.1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.5),
          radius: 1.5,
          colors: [
            GameColors.surface.withOpacity(0.8),
            GameColors.background,
          ],
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // Update particle positions
          for (var particle in _particles) {
            particle.y -= particle.speed;
            if (particle.y < -0.1) {
              particle.y = 1.1;
              particle.x = _random.nextDouble();
            }
          }
          
          return CustomPaint(
            painter: ParticlePainter(particles: _particles),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

/// Represents a single floating particle
class Particle {
  double x;
  double y;
  double size;
  double speed;
  Color color;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
  });
}

/// Custom painter for rendering particles
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint,
      );
    }
    
    // Draw some grid lines for cyberpunk effect
    final gridPaint = Paint()
      ..color = GameColors.gridLine.withOpacity(0.1)
      ..strokeWidth = 1;
    
    // Horizontal lines
    for (int i = 0; i < 20; i++) {
      final y = size.height * (i / 20);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }
    
    // Vertical lines
    for (int i = 0; i < 15; i++) {
      final x = size.width * (i / 15);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}

