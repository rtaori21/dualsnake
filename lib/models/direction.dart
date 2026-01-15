/// Snake Duel - Direction Enum
/// 
/// Defines the four possible movement directions for snakes
/// and provides utility methods for direction manipulation.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created Direction enum with utility methods
///   - Added opposite direction checking

/// Represents the four cardinal directions for snake movement
enum Direction {
  up,
  down,
  left,
  right;

  /// Returns the opposite direction
  Direction get opposite {
    switch (this) {
      case Direction.up:
        return Direction.down;
      case Direction.down:
        return Direction.up;
      case Direction.left:
        return Direction.right;
      case Direction.right:
        return Direction.left;
    }
  }

  /// Returns true if this direction is opposite to the given direction
  bool isOpposite(Direction other) => this == other.opposite;

  /// Returns true if this is a horizontal direction
  bool get isHorizontal => this == Direction.left || this == Direction.right;

  /// Returns true if this is a vertical direction
  bool get isVertical => this == Direction.up || this == Direction.down;

  /// Converts direction to x,y delta values
  ({int dx, int dy}) get delta {
    switch (this) {
      case Direction.up:
        return (dx: 0, dy: -1);
      case Direction.down:
        return (dx: 0, dy: 1);
      case Direction.left:
        return (dx: -1, dy: 0);
      case Direction.right:
        return (dx: 1, dy: 0);
    }
  }

  /// Creates direction from swipe gesture delta
  static Direction fromDelta(double dx, double dy) {
    if (dx.abs() > dy.abs()) {
      return dx > 0 ? Direction.right : Direction.left;
    } else {
      return dy > 0 ? Direction.down : Direction.up;
    }
  }
}

