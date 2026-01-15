/// Snake Duel - Fruit Model
/// 
/// Defines the different types of fruits (power-ups) in the game
/// and their effects on gameplay.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created FruitType enum with all power-up types
///   - Created Fruit class with position and type

import 'dart:ui';
import '../config/theme.dart';
import '../config/constants.dart';
import 'position.dart';

/// Types of fruits/power-ups available in the game
enum FruitType {
  /// Normal fruit: +1 point/size
  normal,
  
  /// Super fruit: +3 points/size
  super_,
  
  /// Poison fruit: Reduces opponent's size by 2
  poison,
  
  /// Ice fruit: Freezes opponent for 3 seconds
  ice,
  
  /// Speed fruit: 1.5x speed for 10 seconds
  speed;

  /// Returns the point value for this fruit type
  int get points {
    switch (this) {
      case FruitType.normal:
        return PowerUpValues.normalFruitPoints;
      case FruitType.super_:
        return PowerUpValues.superFruitPoints;
      case FruitType.poison:
      case FruitType.ice:
      case FruitType.speed:
        return 0; // These don't give points directly
    }
  }

  /// Returns the color for this fruit type
  Color get color {
    switch (this) {
      case FruitType.normal:
        return GameColors.normalFruit;
      case FruitType.super_:
        return GameColors.superFruit;
      case FruitType.poison:
        return GameColors.poisonFruit;
      case FruitType.ice:
        return GameColors.iceFruit;
      case FruitType.speed:
        return GameColors.speedFruit;
    }
  }

  /// Returns the display name for this fruit type
  String get displayName {
    switch (this) {
      case FruitType.normal:
        return 'Normal Fruit';
      case FruitType.super_:
        return 'Super Fruit';
      case FruitType.poison:
        return 'Poison Fruit';
      case FruitType.ice:
        return 'Ice Fruit';
      case FruitType.speed:
        return 'Speed Fruit';
    }
  }

  /// Returns the effect description for this fruit type
  String get effectDescription {
    switch (this) {
      case FruitType.normal:
        return '+1 Point';
      case FruitType.super_:
        return '+3 Points';
      case FruitType.poison:
        return 'Opponent -2 Points';
      case FruitType.ice:
        return 'Freeze Opponent 3s';
      case FruitType.speed:
        return 'Speed Boost 10s';
    }
  }
}

/// Represents a fruit on the game grid
class Fruit {
  final String id;
  final Position position;
  final FruitType type;
  final DateTime spawnTime;

  Fruit({
    required this.id,
    required this.position,
    required this.type,
    DateTime? spawnTime,
  }) : spawnTime = spawnTime ?? DateTime.now();

  /// Creates a fruit from a map (for Firebase serialization)
  factory Fruit.fromMap(Map<String, dynamic> map) {
    return Fruit(
      id: map['id'] as String,
      position: Position.fromMap(map['position'] as Map<String, dynamic>),
      type: FruitType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => FruitType.normal,
      ),
      spawnTime: DateTime.fromMillisecondsSinceEpoch(map['spawnTime'] as int),
    );
  }

  /// Converts fruit to a map (for Firebase serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'position': position.toMap(),
      'type': type.name,
      'spawnTime': spawnTime.millisecondsSinceEpoch,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Fruit && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Fruit($type at $position)';
}

