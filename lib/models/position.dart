/// Snake Duel - Position Model
/// 
/// Represents a position on the game grid with x,y coordinates.
/// Provides utility methods for position manipulation and comparison.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created Position class with grid utilities
///   - Added wrap-around logic for boundaries

import '../config/constants.dart';
import 'direction.dart';

/// Represents a position on the game grid
class Position {
  final int x;
  final int y;

  const Position(this.x, this.y);

  /// Creates a position from a map (for Firebase serialization)
  factory Position.fromMap(Map<String, dynamic> map) {
    return Position(
      map['x'] as int,
      map['y'] as int,
    );
  }

  /// Converts position to a map (for Firebase serialization)
  Map<String, dynamic> toMap() {
    return {
      'x': x,
      'y': y,
    };
  }

  /// Returns a new position moved in the given direction
  Position move(Direction direction) {
    final delta = direction.delta;
    return Position(x + delta.dx, y + delta.dy);
  }

  /// Returns a new position with wrap-around at grid boundaries
  Position moveWithWrap(Direction direction) {
    final delta = direction.delta;
    int newX = (x + delta.dx) % GridConstants.gridWidth;
    int newY = (y + delta.dy) % GridConstants.gridHeight;
    
    // Handle negative modulo
    if (newX < 0) newX += GridConstants.gridWidth;
    if (newY < 0) newY += GridConstants.gridHeight;
    
    return Position(newX, newY);
  }

  /// Checks if this position is within the grid bounds
  bool get isInBounds {
    return x >= 0 && 
           x < GridConstants.gridWidth && 
           y >= 0 && 
           y < GridConstants.gridHeight;
  }

  /// Calculates Manhattan distance to another position
  int distanceTo(Position other) {
    return (x - other.x).abs() + (y - other.y).abs();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.x == x && other.y == y;
  }

  @override
  int get hashCode => x.hashCode ^ y.hashCode;

  @override
  String toString() => 'Position($x, $y)';

  /// Creates a copy of this position
  Position copy() => Position(x, y);
}

