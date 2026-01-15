/// Snake Duel - Fruit Component
/// 
/// Renders fruits/power-ups on the game grid with distinctive
/// visual styles for each type and pulsing animations.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created fruit rendering for all power-up types
///   - Added pulsing glow animations

import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../../config/theme.dart';
import '../../models/fruit.dart';

/// Renders a fruit on the game grid
class FruitComponent extends PositionComponent {
  final Fruit fruit;
  double cellSize;
  Offset offset;
  
  /// Animation timer for pulsing effect
  double _animationTime = 0;

  FruitComponent({
    required this.fruit,
    required this.cellSize,
    required this.offset,
  });

  @override
  void update(double dt) {
    super.update(dt);
    _animationTime += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final x = offset.dx + fruit.position.x * cellSize;
    final y = offset.dy + fruit.position.y * cellSize;
    final center = Offset(x + cellSize / 2, y + cellSize / 2);
    
    // Pulsing animation
    final pulse = 1.0 + 0.1 * sin(_animationTime * 4);
    final baseSize = cellSize * 0.35 * pulse;
    
    switch (fruit.type) {
      case FruitType.normal:
        _drawNormalFruit(canvas, center, baseSize);
        break;
      case FruitType.super_:
        _drawSuperFruit(canvas, center, baseSize);
        break;
      case FruitType.poison:
        _drawPoisonFruit(canvas, center, baseSize);
        break;
      case FruitType.ice:
        _drawIceFruit(canvas, center, baseSize);
        break;
      case FruitType.speed:
        _drawSpeedFruit(canvas, center, baseSize);
        break;
    }
  }

  /// Draws normal fruit (red circle)
  void _drawNormalFruit(Canvas canvas, Offset center, double size) {
    // Glow
    final glowPaint = Paint()
      ..color = GameColors.normalFruit.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
    
    canvas.drawCircle(center, size * 1.2, glowPaint);
    
    // Main circle
    final paint = Paint()
      ..color = GameColors.normalFruit
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, size, paint);
    
    // Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(center.dx - size * 0.3, center.dy - size * 0.3),
      size * 0.25,
      highlightPaint,
    );
  }

  /// Draws super fruit (gold star)
  void _drawSuperFruit(Canvas canvas, Offset center, double size) {
    // Glow
    final glowPaint = Paint()
      ..color = GameColors.superFruit.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10);
    
    _drawStar(canvas, center, size * 1.3, glowPaint);
    
    // Main star
    final paint = Paint()
      ..color = GameColors.superFruit
      ..style = PaintingStyle.fill;
    
    _drawStar(canvas, center, size, paint);
    
    // Inner star highlight
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    
    _drawStar(canvas, center, size * 0.5, innerPaint);
  }

  /// Draws a 5-pointed star
  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    const points = 5;
    final outerRadius = size;
    final innerRadius = size * 0.4;
    
    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i * pi / points) - pi / 2;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    
    canvas.drawPath(path, paint);
  }

  /// Draws poison fruit (purple X)
  void _drawPoisonFruit(Canvas canvas, Offset center, double size) {
    // Glow
    final glowPaint = Paint()
      ..color = GameColors.poisonFruit.withOpacity(0.4)
      ..strokeWidth = size * 0.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
    
    canvas.drawLine(
      Offset(center.dx - size, center.dy - size),
      Offset(center.dx + size, center.dy + size),
      glowPaint,
    );
    canvas.drawLine(
      Offset(center.dx + size, center.dy - size),
      Offset(center.dx - size, center.dy + size),
      glowPaint,
    );
    
    // Main X
    final paint = Paint()
      ..color = GameColors.poisonFruit
      ..strokeWidth = size * 0.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(
      Offset(center.dx - size, center.dy - size),
      Offset(center.dx + size, center.dy + size),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + size, center.dy - size),
      Offset(center.dx - size, center.dy + size),
      paint,
    );
    
    // Skull icon in center
    final skullPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, size * 0.3, skullPaint);
  }

  /// Draws ice fruit (blue cube)
  void _drawIceFruit(Canvas canvas, Offset center, double size) {
    // Glow
    final glowPaint = Paint()
      ..color = GameColors.iceFruit.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
    
    final glowRect = Rect.fromCenter(
      center: center,
      width: size * 2.4,
      height: size * 2.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(glowRect, Radius.circular(size * 0.2)),
      glowPaint,
    );
    
    // Main cube
    final paint = Paint()
      ..color = GameColors.iceFruit
      ..style = PaintingStyle.fill;
    
    final rect = Rect.fromCenter(
      center: center,
      width: size * 2,
      height: size * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size * 0.2)),
      paint,
    );
    
    // Ice crystal pattern
    final crystalPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(
      Offset(center.dx, center.dy - size * 0.6),
      Offset(center.dx, center.dy + size * 0.6),
      crystalPaint,
    );
    canvas.drawLine(
      Offset(center.dx - size * 0.6, center.dy),
      Offset(center.dx + size * 0.6, center.dy),
      crystalPaint,
    );
  }

  /// Draws speed fruit (yellow lightning)
  void _drawSpeedFruit(Canvas canvas, Offset center, double size) {
    // Glow
    final glowPaint = Paint()
      ..color = GameColors.speedFruit.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10);
    
    canvas.drawCircle(center, size * 1.3, glowPaint);
    
    // Background circle
    final bgPaint = Paint()
      ..color = GameColors.neonOrange
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, size, bgPaint);
    
    // Lightning bolt
    final path = Path();
    path.moveTo(center.dx - size * 0.2, center.dy - size * 0.7);
    path.lineTo(center.dx + size * 0.3, center.dy - size * 0.1);
    path.lineTo(center.dx, center.dy - size * 0.1);
    path.lineTo(center.dx + size * 0.2, center.dy + size * 0.7);
    path.lineTo(center.dx - size * 0.3, center.dy + size * 0.1);
    path.lineTo(center.dx, center.dy + size * 0.1);
    path.close();
    
    final boltPaint = Paint()
      ..color = GameColors.speedFruit
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(path, boltPaint);
  }

  /// Updates the rendering size
  void updateSize(double newCellSize, Offset newOffset) {
    cellSize = newCellSize;
    offset = newOffset;
  }
}

