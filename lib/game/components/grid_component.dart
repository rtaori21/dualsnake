/// Snake Duel - Grid Component
/// 
/// Renders the game grid background with subtle grid lines
/// for visual guidance during gameplay.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created grid rendering with neon aesthetic

import 'dart:ui';
import 'package:flame/components.dart';
import '../../config/theme.dart';

/// Renders the game grid background
class GridComponent extends PositionComponent {
  final int gridWidth;
  final int gridHeight;
  double cellSize;
  Offset offset;

  GridComponent({
    required this.gridWidth,
    required this.gridHeight,
    required this.cellSize,
    required this.offset,
  });

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final gridPaint = Paint()
      ..color = GameColors.gridLine.withOpacity(0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    final borderPaint = Paint()
      ..color = GameColors.neonGreen.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    final bgPaint = Paint()
      ..color = GameColors.gridBackground;
    
    // Draw background
    canvas.drawRect(
      Rect.fromLTWH(
        offset.dx,
        offset.dy,
        gridWidth * cellSize,
        gridHeight * cellSize,
      ),
      bgPaint,
    );
    
    // Draw vertical grid lines
    for (int x = 0; x <= gridWidth; x++) {
      canvas.drawLine(
        Offset(offset.dx + x * cellSize, offset.dy),
        Offset(offset.dx + x * cellSize, offset.dy + gridHeight * cellSize),
        gridPaint,
      );
    }
    
    // Draw horizontal grid lines
    for (int y = 0; y <= gridHeight; y++) {
      canvas.drawLine(
        Offset(offset.dx, offset.dy + y * cellSize),
        Offset(offset.dx + gridWidth * cellSize, offset.dy + y * cellSize),
        gridPaint,
      );
    }
    
    // Draw border with glow effect
    final borderRect = Rect.fromLTWH(
      offset.dx,
      offset.dy,
      gridWidth * cellSize,
      gridHeight * cellSize,
    );
    
    // Outer glow
    final glowPaint = Paint()
      ..color = GameColors.neonGreen.withOpacity(0.2)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
    
    canvas.drawRect(borderRect, glowPaint);
    canvas.drawRect(borderRect, borderPaint);
  }

  /// Updates the grid size
  void updateSize(double newCellSize, Offset newOffset) {
    cellSize = newCellSize;
    offset = newOffset;
  }
}

