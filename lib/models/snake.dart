/// Snake Duel - Snake Model
/// 
/// Represents a snake in the game with its body positions,
/// direction, and various status effects.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created Snake class with body management
///   - Added status effects (frozen, speed boost, invincible)

import 'dart:ui';
import '../config/constants.dart';
import '../config/theme.dart';
import 'direction.dart';
import 'position.dart';

/// Represents a player's snake in the game
class Snake {
  /// Unique identifier (1 or 2 for players)
  final int playerId;
  
  /// The body segments of the snake (head is first)
  List<Position> body;
  
  /// Current movement direction
  Direction direction;
  
  /// Next direction (queued from input)
  Direction? nextDirection;
  
  /// Whether the snake is currently frozen
  bool isFrozen;
  
  /// When the freeze effect expires
  DateTime? freezeEndTime;
  
  /// Whether the snake has speed boost active
  bool hasSpeedBoost;
  
  /// When the speed boost expires
  DateTime? speedBoostEndTime;
  
  /// Whether the snake is invincible (after respawn)
  bool isInvincible;
  
  /// When invincibility expires
  DateTime? invincibilityEndTime;

  Snake({
    required this.playerId,
    required this.body,
    required this.direction,
    this.nextDirection,
    this.isFrozen = false,
    this.freezeEndTime,
    this.hasSpeedBoost = false,
    this.speedBoostEndTime,
    this.isInvincible = false,
    this.invincibilityEndTime,
  });

  /// Creates a snake at the default starting position
  factory Snake.spawn({
    required int playerId,
    int? startX,
    int? startY,
    Direction? direction,
  }) {
    final x = startX ?? (playerId == 1 
        ? SpawnPositions.player1StartX 
        : SpawnPositions.player2StartX);
    final y = startY ?? (playerId == 1 
        ? SpawnPositions.player1StartY 
        : SpawnPositions.player2StartY);
    final dir = direction ?? (playerId == 1 ? Direction.right : Direction.left);
    
    // Create initial body segments
    final body = <Position>[];
    for (int i = 0; i < SpawnPositions.initialSnakeLength; i++) {
      final offset = dir.opposite.delta;
      body.add(Position(x + (offset.dx * i), y + (offset.dy * i)));
    }
    
    return Snake(
      playerId: playerId,
      body: body,
      direction: dir,
    );
  }

  /// Creates a snake from a map (for Firebase serialization)
  factory Snake.fromMap(Map<String, dynamic> map) {
    return Snake(
      playerId: map['playerId'] as int,
      body: (map['body'] as List)
          .map((p) => Position.fromMap(p as Map<String, dynamic>))
          .toList(),
      direction: Direction.values.firstWhere(
        (d) => d.name == map['direction'],
        orElse: () => Direction.right,
      ),
      isFrozen: map['isFrozen'] as bool? ?? false,
      hasSpeedBoost: map['hasSpeedBoost'] as bool? ?? false,
      isInvincible: map['isInvincible'] as bool? ?? false,
    );
  }

  /// Converts snake to a map (for Firebase serialization)
  Map<String, dynamic> toMap() {
    return {
      'playerId': playerId,
      'body': body.map((p) => p.toMap()).toList(),
      'direction': direction.name,
      'isFrozen': isFrozen,
      'hasSpeedBoost': hasSpeedBoost,
      'isInvincible': isInvincible,
    };
  }

  /// Returns the head position of the snake
  Position get head => body.first;

  /// Returns the current length/score of the snake
  int get length => body.length;

  /// Returns the color for this snake
  Color get color => playerId == 1 ? GameColors.player1 : GameColors.player2;

  /// Changes the snake's direction (if valid)
  void changeDirection(Direction newDirection) {
    // Can't reverse direction
    if (!direction.isOpposite(newDirection)) {
      nextDirection = newDirection;
    }
  }

  /// Moves the snake one step in its current direction
  void move({bool grow = false}) {
    if (isFrozen) return;
    
    // Apply queued direction change
    if (nextDirection != null && !direction.isOpposite(nextDirection!)) {
      direction = nextDirection!;
      nextDirection = null;
    }
    
    // Calculate new head position with wrap-around
    final newHead = head.moveWithWrap(direction);
    
    // Add new head
    body.insert(0, newHead);
    
    // Remove tail if not growing
    if (!grow) {
      body.removeLast();
    }
  }

  /// Grows the snake by the specified amount
  void grow(int amount) {
    // Add segments at the tail
    for (int i = 0; i < amount; i++) {
      body.add(body.last.copy());
    }
  }

  /// Shrinks the snake by the specified amount (minimum size enforced)
  void shrink(int amount) {
    final newLength = (body.length - amount).clamp(
      PowerUpValues.minimumSnakeSize,
      body.length,
    );
    while (body.length > newLength) {
      body.removeLast();
    }
  }

  /// Checks if the snake's head collides with its own body
  bool get hasSelfCollision {
    if (isInvincible) return false;
    return body.skip(1).any((segment) => segment == head);
  }

  /// Checks if the snake's head is at the given position
  bool isAt(Position position) => head == position;

  /// Checks if any part of the snake occupies the given position
  bool occupies(Position position) => body.contains(position);

  /// Checks if the snake's head collides with another snake's body
  bool collidesWithSnake(Snake other) {
    if (isInvincible) return false;
    return other.body.any((segment) => segment == head);
  }

  /// Resets the snake to its spawn position
  void respawn() {
    final x = playerId == 1 
        ? SpawnPositions.player1StartX 
        : SpawnPositions.player2StartX;
    final y = playerId == 1 
        ? SpawnPositions.player1StartY 
        : SpawnPositions.player2StartY;
    final dir = playerId == 1 ? Direction.right : Direction.left;
    
    // Keep current length but reset position
    final currentLength = body.length;
    body.clear();
    
    for (int i = 0; i < currentLength; i++) {
      final offset = dir.opposite.delta;
      body.add(Position(x + (offset.dx * i), y + (offset.dy * i)));
    }
    
    direction = dir;
    nextDirection = null;
    
    // Grant invincibility
    isInvincible = true;
    invincibilityEndTime = DateTime.now().add(
      Duration(seconds: TimingConstants.invincibilityDuration),
    );
  }

  /// Applies freeze effect to the snake
  void freeze() {
    isFrozen = true;
    freezeEndTime = DateTime.now().add(
      Duration(seconds: TimingConstants.freezeDuration),
    );
  }

  /// Applies speed boost to the snake
  void applySpeedBoost() {
    hasSpeedBoost = true;
    speedBoostEndTime = DateTime.now().add(
      Duration(seconds: TimingConstants.speedBoostDuration),
    );
  }

  /// Updates status effects based on current time
  void updateEffects() {
    final now = DateTime.now();
    
    if (isFrozen && freezeEndTime != null && now.isAfter(freezeEndTime!)) {
      isFrozen = false;
      freezeEndTime = null;
    }
    
    if (hasSpeedBoost && speedBoostEndTime != null && now.isAfter(speedBoostEndTime!)) {
      hasSpeedBoost = false;
      speedBoostEndTime = null;
    }
    
    if (isInvincible && invincibilityEndTime != null && now.isAfter(invincibilityEndTime!)) {
      isInvincible = false;
      invincibilityEndTime = null;
    }
  }

  /// Returns the current tick rate for this snake
  int get tickRate {
    if (isFrozen) return 999999; // Effectively stopped
    if (hasSpeedBoost) return TimingConstants.fastTickRate;
    return TimingConstants.baseTickRate;
  }

  @override
  String toString() => 'Snake(P$playerId, length: $length, head: $head)';
}

