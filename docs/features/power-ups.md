# Power-ups Feature

## Overview
Power-ups add strategic depth to the game with 5 different fruit types, each with unique effects.

## Power-up Types

### Normal Fruit 🔴
- **Visual**: Red circle with highlight
- **Effect**: +1 size/score
- **Spawn Rate**: 70%
- **Strategy**: Safe, consistent growth

### Super Fruit ⭐
- **Visual**: Gold 5-pointed star
- **Effect**: +3 size/score
- **Spawn Rate**: ~7.5% (30% × 25%)
- **Strategy**: High value target, worth prioritizing

### Poison Fruit ☠️
- **Visual**: Purple X with skull center
- **Effect**: Reduces opponent's size by 2 (minimum 3)
- **Spawn Rate**: ~7.5%
- **Strategy**: Offensive play, shrink your opponent

### Ice Fruit 🧊
- **Visual**: Cyan/blue cube with crystal pattern
- **Effect**: Freezes opponent for 3 seconds
- **Spawn Rate**: ~7.5%
- **Strategy**: Control opponent, grab fruits while they're frozen

### Speed Fruit ⚡
- **Visual**: Lightning bolt on orange circle
- **Effect**: 1.5x speed for 10 seconds
- **Spawn Rate**: ~7.5%
- **Strategy**: Grab fruits faster, but harder to control

## Implementation Details

### Fruit Spawning Logic

```dart
// From game_provider.dart
void _spawnFruit() {
  // Find valid position (not on snake or existing fruit)
  Position? position = findValidPosition();
  
  // Determine type (30% chance for special)
  FruitType type;
  if (random.nextDouble() < 0.3) {
    // Random special type
    type = [super_, poison, ice, speed].random();
  } else {
    type = FruitType.normal;
  }
  
  // Add to game state
  gameState.fruits.add(Fruit(id: uuid.v4(), position: position, type: type));
}
```

### Effect Application

```dart
void _applyFruitEffect(Snake snake, Fruit fruit) {
  final opponent = getOpponentSnake(snake);
  
  switch (fruit.type) {
    case FruitType.normal:
      snake.grow(1);
      break;
    case FruitType.super_:
      snake.grow(3);
      break;
    case FruitType.poison:
      opponent.shrink(2);  // Min size enforced
      break;
    case FruitType.ice:
      opponent.freeze();   // 3-second freeze
      break;
    case FruitType.speed:
      snake.applySpeedBoost();  // 10-second 1.5x speed
      break;
  }
}
```

## Files Changed

| File | Changes |
|------|---------|
| `lib/models/fruit.dart` | Fruit model and FruitType enum |
| `lib/models/snake.dart` | Status effects (frozen, speed boost) |
| `lib/providers/game_provider.dart` | Spawning and effect logic |
| `lib/game/components/fruit_component.dart` | Fruit rendering for each type |
| `lib/config/constants.dart` | Power-up configuration values |

## Configuration

Located in `lib/config/constants.dart`:

```dart
class PowerUpValues {
  static const int normalFruitPoints = 1;
  static const int superFruitPoints = 3;
  static const int poisonFruitPenalty = 2;
  static const int minimumSnakeSize = 3;
  static const double speedMultiplier = 1.5;
  static const int maxFruitsOnScreen = 5;
  static const double specialFruitChance = 0.3;
}

class TimingConstants {
  static const int freezeDuration = 3;      // seconds
  static const int speedBoostDuration = 10; // seconds
}
```

## Visual Effects

### Pulsing Animation
All fruits have a pulsing glow animation:
```dart
final pulse = 1.0 + 0.1 * sin(animationTime * 4);
final baseSize = cellSize * 0.35 * pulse;
```

### Glow Effects
Each fruit type has a distinct glow color matching its base color.

### Status Indicators
- **Frozen Snake**: Blue tint, snowflake icon above head
- **Speed Boost**: Yellow tint, lightning icon above head
- Both effects show countdown/duration remaining

## Balance Considerations

1. **Poison & Ice don't give points**: Risk/reward tradeoff
2. **Minimum size of 3**: Prevents complete elimination
3. **Speed boost is double-edged**: Faster but harder to control
4. **Max 5 fruits on screen**: Prevents clustering
5. **5-second spawn interval**: Steady fruit availability

