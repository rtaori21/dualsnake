# AI Opponent Feature

## Overview
The AI opponent provides a single-player experience by controlling Player 2's snake. The AI uses a simple but effective "move toward nearest fruit" strategy with collision avoidance.

## AI Behavior

### Strategy: Greedy Pathfinding
1. Find the nearest fruit to AI snake's head
2. Determine preferred direction toward that fruit
3. Check if preferred direction would cause collision
4. If collision, try alternative safe directions
5. If no safe direction, continue current direction

### Code Implementation

```dart
void _updateAI() {
  final aiSnake = gameState.snake2;
  if (aiSnake.isFrozen) return;
  
  // Find nearest fruit
  Fruit? nearestFruit;
  int nearestDistance = 999999;
  
  for (final fruit in gameState.fruits) {
    final distance = aiSnake.head.distanceTo(fruit.position);
    if (distance < nearestDistance) {
      nearestDistance = distance;
      nearestFruit = fruit;
    }
  }
  
  if (nearestFruit == null) return;
  
  // Calculate direction to fruit (with wrap-around consideration)
  final dx = nearestFruit.position.x - aiSnake.head.x;
  final dy = nearestFruit.position.y - aiSnake.head.y;
  
  // Handle wrap-around for shorter path
  final wrapDx = dx > gridWidth / 2 ? dx - gridWidth : 
                 dx < -gridWidth / 2 ? dx + gridWidth : dx;
  final wrapDy = dy > gridHeight / 2 ? dy - gridHeight :
                 dy < -gridHeight / 2 ? dy + gridHeight : dy;
  
  // Determine preferred direction
  Direction? preferredDirection;
  if (wrapDx.abs() > wrapDy.abs()) {
    preferredDirection = wrapDx > 0 ? Direction.right : Direction.left;
  } else if (wrapDy != 0) {
    preferredDirection = wrapDy > 0 ? Direction.down : Direction.up;
  }
  
  // Check for collision and apply direction
  if (preferredDirection != null && 
      !aiSnake.direction.isOpposite(preferredDirection)) {
    final nextPos = aiSnake.head.moveWithWrap(preferredDirection);
    if (!_wouldCollide(nextPos, aiSnake)) {
      aiSnake.changeDirection(preferredDirection);
      return;
    }
  }
  
  // Try alternative safe directions
  final directions = [Direction.up, Direction.down, Direction.left, Direction.right];
  directions.shuffle();
  
  for (final dir in directions) {
    if (aiSnake.direction.isOpposite(dir)) continue;
    final nextPos = aiSnake.head.moveWithWrap(dir);
    if (!_wouldCollide(nextPos, aiSnake)) {
      aiSnake.changeDirection(dir);
      return;
    }
  }
}
```

### Collision Avoidance

The AI checks if a potential move would cause collision:
```dart
bool _wouldCollide(Position pos, Snake snake) {
  // Check self-collision (skip head)
  if (snake.body.skip(1).any((s) => s == pos)) return true;
  
  // Check collision with player's snake
  final otherSnake = snake.playerId == 1 ? gameState.snake2 : gameState.snake1;
  if (otherSnake.body.any((s) => s == pos)) return true;
  
  return false;
}
```

## AI Characteristics

### Strengths
- Always moves toward nearest fruit
- Considers wrap-around for shortest path
- Avoids collisions with both snakes
- Never reverses direction (illegal move)

### Weaknesses
- Greedy approach - doesn't plan ahead
- No strategic fruit selection (ignores power-up types)
- Doesn't actively block or attack player
- Can get trapped in corners

## Configuration

AI uses same tick rate as player snake (from `constants.dart`):
```dart
// Base speed
static const int baseTickRate = 150; // ms

// Speed boost multiplier (same as player)
static const double speedMultiplier = 1.5;
```

## Difficulty Considerations

### Current: Medium
- Same speed as player
- Basic pathfinding
- Reactive collision avoidance

### Future Enhancements

#### Easy Mode
- Slower tick rate
- Random direction changes
- Reduced fruit priority

#### Hard Mode
- Faster tick rate
- Look-ahead pathfinding
- Power-up prioritization
- Active player interference

## Files Changed

| File | Changes |
|------|---------|
| `lib/providers/game_provider.dart` | AI logic in `_updateAI()` method |

## Testing Scenarios

1. **Fruit Pursuit**: AI moves toward nearest fruit
2. **Wrap-around**: AI takes shorter path through walls
3. **Self-avoidance**: AI doesn't hit its own body
4. **Player-avoidance**: AI avoids player's snake
5. **Frozen State**: AI doesn't move when frozen
6. **Speed Boost**: AI respects speed changes

## Known Behaviors

1. AI may appear to "chase" you if you're between it and a fruit
2. AI prioritizes distance, not fruit value (may ignore super fruit for closer normal fruit)
3. AI can "dance" in place if surrounded (shuffles through safe directions)
4. AI doesn't predict player movement

