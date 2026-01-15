/// Snake Duel - Snake Component
/// 
/// Renders a snake on the game grid with smooth animations,
/// glow effects, and status indicators (frozen, invincible, speed).
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created snake rendering with neon glow effects
///   - Added status effect visualizations

import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../../config/theme.dart';
import '../../models/direction.dart';
import '../../models/snake.dart';

/// Renders a snake on the game grid
class SnakeComponent extends PositionComponent {
  Snake snake;
  double cellSize;
  Offset offset;
  
  /// Animation timer for effects
  double _animationTime = 0;

  SnakeComponent({
    required this.snake,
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
    
    if (snake.body.isEmpty) return;
    
    // Determine snake color based on status
    Color snakeColor = snake.color;
    
    if (snake.isFrozen) {
      snakeColor = GameColors.iceFruit;
    } else if (snake.hasSpeedBoost) {
      snakeColor = GameColors.speedFruit;
    }
    
    // Blinking effect for invincibility
    final isVisible = !snake.isInvincible || 
        (sin(_animationTime * 10) > 0);
    
    if (!isVisible) return;
    
    // Draw body segments
    for (int i = snake.body.length - 1; i >= 0; i--) {
      final segment = snake.body[i];
      final isHead = i == 0;
      
      // Calculate segment position
      final x = offset.dx + segment.x * cellSize;
      final y = offset.dy + segment.y * cellSize;
      
      // Segment rectangle with padding
      final padding = cellSize * 0.1;
      final rect = Rect.fromLTWH(
        x + padding,
        y + padding,
        cellSize - padding * 2,
        cellSize - padding * 2,
      );
      
      // Fade color for tail segments
      final alpha = isHead ? 1.0 : (0.5 + 0.5 * (snake.body.length - i) / snake.body.length);
      final segmentColor = snakeColor.withOpacity(alpha.clamp(0.3, 1.0));
      
      // Draw glow effect
      final glowPaint = Paint()
        ..color = snakeColor.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cellSize * 0.2)),
        glowPaint,
      );
      
      // Draw segment
      final segmentPaint = Paint()
        ..color = segmentColor
        ..style = PaintingStyle.fill;
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cellSize * 0.2)),
        segmentPaint,
      );
      
      // Draw head details
      if (isHead) {
        _drawHead(canvas, x, y, segmentColor);
      }
    }
    
    // Draw status effect indicator
    if (snake.hasSpeedBoost) {
      _drawSpeedIndicator(canvas);
    }
    
    if (snake.isFrozen) {
      _drawFrozenIndicator(canvas);
    }
  }

  /// Draws the snake head with eyes
  void _drawHead(Canvas canvas, double x, double y, Color color) {
    final padding = cellSize * 0.1;
    
    // Eye positions based on direction
    double eye1X, eye1Y, eye2X, eye2Y;
    final eyeSize = cellSize * 0.15;
    
    switch (snake.direction) {
      case Direction.up:
        eye1X = x + cellSize * 0.3;
        eye1Y = y + cellSize * 0.3;
        eye2X = x + cellSize * 0.7;
        eye2Y = y + cellSize * 0.3;
        break;
      case Direction.down:
        eye1X = x + cellSize * 0.3;
        eye1Y = y + cellSize * 0.7;
        eye2X = x + cellSize * 0.7;
        eye2Y = y + cellSize * 0.7;
        break;
      case Direction.left:
        eye1X = x + cellSize * 0.3;
        eye1Y = y + cellSize * 0.3;
        eye2X = x + cellSize * 0.3;
        eye2Y = y + cellSize * 0.7;
        break;
      case Direction.right:
        eye1X = x + cellSize * 0.7;
        eye1Y = y + cellSize * 0.3;
        eye2X = x + cellSize * 0.7;
        eye2Y = y + cellSize * 0.7;
        break;
    }
    
    // Draw eyes
    final eyePaint = Paint()
      ..color = GameColors.background
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(eye1X, eye1Y), eyeSize, eyePaint);
    canvas.drawCircle(Offset(eye2X, eye2Y), eyeSize, eyePaint);
    
    // Draw pupils
    final pupilPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(eye1X, eye1Y), eyeSize * 0.5, pupilPaint);
    canvas.drawCircle(Offset(eye2X, eye2Y), eyeSize * 0.5, pupilPaint);
  }

  /// Draws speed boost indicator
  void _drawSpeedIndicator(Canvas canvas) {
    final head = snake.body.first;
    final x = offset.dx + head.x * cellSize + cellSize / 2;
    final y = offset.dy + head.y * cellSize - cellSize * 0.3;
    
    // Lightning bolt icon
    final path = Path();
    path.moveTo(x - 3, y - 6);
    path.lineTo(x + 3, y);
    path.lineTo(x, y);
    path.lineTo(x + 3, y + 6);
    path.lineTo(x - 3, y);
    path.lineTo(x, y);
    path.close();
    
    final paint = Paint()
      ..color = GameColors.speedFruit
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(path, paint);
  }

  /// Draws frozen indicator
  void _drawFrozenIndicator(Canvas canvas) {
    final head = snake.body.first;
    final x = offset.dx + head.x * cellSize + cellSize / 2;
    final y = offset.dy + head.y * cellSize - cellSize * 0.3;
    
    // Snowflake icon (simplified)
    final paint = Paint()
      ..color = GameColors.iceFruit
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    // Draw cross
    canvas.drawLine(Offset(x - 6, y), Offset(x + 6, y), paint);
    canvas.drawLine(Offset(x, y - 6), Offset(x, y + 6), paint);
    canvas.drawLine(Offset(x - 4, y - 4), Offset(x + 4, y + 4), paint);
    canvas.drawLine(Offset(x - 4, y + 4), Offset(x + 4, y - 4), paint);
  }

  /// Updates the snake reference
  void updateSnake(Snake newSnake) {
    snake = newSnake;
  }

  /// Updates the rendering size
  void updateSize(double newCellSize, Offset newOffset) {
    cellSize = newCellSize;
    offset = newOffset;
  }
}

