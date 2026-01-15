# Core Gameplay Feature

## Overview
The core gameplay feature implements the main snake game mechanics including movement, collision detection, wall wrap-around, and win conditions.

## Features

### Snake Movement
- 4-way directional control (up, down, left, right)
- Swipe gestures on touch screens
- Cannot reverse direction (180° turns blocked)
- Configurable tick rate (base: 150ms per move)

### Collision Handling

#### Wall Collision (Wrap-around)
- Snakes wrap to the opposite side when hitting boundaries
- No death on wall collision
- Implemented in `Position.moveWithWrap()`

#### Self-Collision
- Snake respawns at starting position when hitting own body
- Size is preserved on respawn
- 2-second invincibility granted after respawn
- Visual blinking effect during invincibility

#### Opponent Collision
- Same behavior as self-collision
- Snake respawns at starting position
- Size preserved, invincibility granted

### Win Condition
- 3-minute (180 second) match duration
- Player with highest snake length at 0:00 wins
- Tie possible if lengths are equal

## Files Changed

| File | Changes |
|------|---------|
| `lib/models/snake.dart` | Snake model with body management, status effects |
| `lib/models/position.dart` | Position class with wrap-around logic |
| `lib/models/direction.dart` | Direction enum with utility methods |
| `lib/models/game_state.dart` | Complete game state management |
| `lib/providers/game_provider.dart` | Game logic, timers, collision detection |
| `lib/game/snake_duel_game.dart` | Flame game integration |
| `lib/game/components/snake_component.dart` | Snake rendering with effects |

## Configuration

Located in `lib/config/constants.dart`:

```dart
// Grid size
static const int gridWidth = 20;
static const int gridHeight = 30;

// Timing
static const int gameDuration = 180; // seconds
static const int baseTickRate = 150; // ms
static const int invincibilityDuration = 2; // seconds

// Spawn positions
static const int player1StartX = 3;
static const int player1StartY = 3;
static const int player2StartX = 16;
static const int player2StartY = 3;
```

## How to Use

### Starting a Game
```dart
final gameProvider = context.read<GameProvider>();
gameProvider.startSinglePlayerGame();
```

### Changing Direction
```dart
gameProvider.changeDirection(Direction.up);
```

### Pausing/Resuming
```dart
gameProvider.pauseGame();
gameProvider.resumeGame();
```

## Testing Scenarios

1. **Movement Test**: Verify snake moves in correct direction
2. **Wrap-around Test**: Snake should appear on opposite side at boundary
3. **Self-collision Test**: Snake respawns with preserved length
4. **Timer Test**: Game ends after 180 seconds
5. **Win Condition Test**: Higher length determines winner

