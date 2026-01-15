/// Snake Duel - Game Provider
/// 
/// Manages the game state, snake movement, collisions,
/// power-ups, and AI logic for single-player mode.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Set up game state management
///   - Implemented fruit spawning and collision detection

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../config/constants.dart';
import '../models/direction.dart';
import '../models/fruit.dart';
import '../models/game_state.dart';
import '../models/position.dart';
import '../models/snake.dart';

/// Manages the game state and logic
class GameProvider extends ChangeNotifier {
  GameState? _gameState;
  Timer? _gameTimer;
  Timer? _snake1Timer;
  Timer? _snake2Timer;
  Timer? _fruitTimer;
  final Random _random = Random();
  final Uuid _uuid = const Uuid();
  
  int _localPlayerId = 1;
  int _countdownValue = 3;
  
  /// Callbacks for game events
  VoidCallback? onGameStart;
  VoidCallback? onGameEnd;
  void Function(int playerId, FruitType type)? onFruitCollected;
  void Function(int playerId)? onCollision;

  /// The current game state
  GameState? get gameState => _gameState;
  
  /// The local player's ID (1 or 2)
  int get localPlayerId => _localPlayerId;
  
  /// Current countdown value
  int get countdownValue => _countdownValue;
  
  /// Whether a game is active
  bool get isGameActive => 
      _gameState != null && 
      (_gameState!.status == GameStatus.playing ||
       _gameState!.status == GameStatus.countdown);

  /// Starts a new single-player game against AI
  void startSinglePlayerGame() {
    _gameState = GameState.singlePlayer();
    _localPlayerId = 1;
    _startCountdown();
    notifyListeners();
  }

  /// Starts a new multiplayer game
  void startMultiplayerGame({
    required String roomId,
    required bool isHost,
  }) {
    _gameState = GameState.multiplayer(roomId: roomId, isHost: isHost);
    _localPlayerId = isHost ? 1 : 2;
    notifyListeners();
  }

  /// Initiates the countdown before game starts
  void _startCountdown() {
    _countdownValue = TimingConstants.startCountdown;
    _gameState!.status = GameStatus.countdown;
    notifyListeners();
    
    Timer.periodic(const Duration(seconds: 1), (timer) {
      _countdownValue--;
      notifyListeners();
      
      if (_countdownValue <= 0) {
        timer.cancel();
        _beginGame();
      }
    });
  }

  /// Actually starts the game after countdown
  void _beginGame() {
    if (_gameState == null) return;
    
    _gameState!.status = GameStatus.playing;
    
    // Spawn initial fruits
    _spawnFruit();
    _spawnFruit();
    _spawnFruit();
    
    // Start game timer
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateGameTime();
    });
    
    // Start snake movement timers
    _startSnakeTimers();
    
    // Start fruit spawn timer
    _fruitTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_gameState!.fruits.length < PowerUpValues.maxFruitsOnScreen) {
        _spawnFruit();
      }
    });
    
    onGameStart?.call();
    notifyListeners();
  }

  /// Starts movement timers for both snakes
  void _startSnakeTimers() {
    _snake1Timer?.cancel();
    _snake2Timer?.cancel();
    
    _snake1Timer = Timer.periodic(
      Duration(milliseconds: _gameState!.snake1.tickRate),
      (_) => _moveSnake(_gameState!.snake1),
    );
    
    if (_gameState!.isAiGame) {
      // AI movement timer
      _snake2Timer = Timer.periodic(
        Duration(milliseconds: _gameState!.snake2.tickRate),
        (_) {
          _updateAI();
          _moveSnake(_gameState!.snake2);
        },
      );
    } else {
      _snake2Timer = Timer.periodic(
        Duration(milliseconds: _gameState!.snake2.tickRate),
        (_) => _moveSnake(_gameState!.snake2),
      );
    }
  }

  /// Updates the game timer
  void _updateGameTime() {
    if (_gameState == null || _gameState!.status != GameStatus.playing) return;
    
    _gameState!.remainingTime--;
    
    // Update snake effects
    _gameState!.snake1.updateEffects();
    _gameState!.snake2.updateEffects();
    
    // Restart timers if speed changed
    _restartSnakeTimersIfNeeded();
    
    if (_gameState!.remainingTime <= 0) {
      _endGame();
    }
    
    notifyListeners();
  }

  /// Restarts snake timers if their speed has changed
  void _restartSnakeTimersIfNeeded() {
    // Check if we need to restart due to speed changes
    // This is a simplified check - in production, track previous tick rates
    _startSnakeTimers();
  }

  /// Moves a snake one step
  void _moveSnake(Snake snake) {
    if (_gameState == null || _gameState!.status != GameStatus.playing) return;
    if (snake.isFrozen) return;
    
    // Check for fruit collision at current head position before moving
    _checkFruitCollision(snake);
    
    // Move snake
    snake.move();
    
    // Check for self-collision
    if (snake.hasSelfCollision) {
      onCollision?.call(snake.playerId);
      snake.respawn();
    }
    
    // Check for collision with other snake
    final otherSnake = snake.playerId == 1 
        ? _gameState!.snake2 
        : _gameState!.snake1;
    
    if (snake.collidesWithSnake(otherSnake)) {
      onCollision?.call(snake.playerId);
      snake.respawn();
    }
    
    notifyListeners();
  }

  /// Checks if a snake has collected a fruit
  void _checkFruitCollision(Snake snake) {
    if (_gameState == null) return;
    
    final collectedFruit = _gameState!.fruits.firstWhere(
      (fruit) => fruit.position == snake.head,
      orElse: () => Fruit(
        id: '',
        position: const Position(-1, -1),
        type: FruitType.normal,
      ),
    );
    
    if (collectedFruit.id.isEmpty) return;
    
    // Remove the fruit
    _gameState!.fruits.removeWhere((f) => f.id == collectedFruit.id);
    
    // Apply fruit effect
    _applyFruitEffect(snake, collectedFruit);
    
    onFruitCollected?.call(snake.playerId, collectedFruit.type);
  }

  /// Applies the effect of a collected fruit
  void _applyFruitEffect(Snake snake, Fruit fruit) {
    final otherSnake = snake.playerId == 1 
        ? _gameState!.snake2 
        : _gameState!.snake1;
    
    switch (fruit.type) {
      case FruitType.normal:
        snake.grow(PowerUpValues.normalFruitPoints);
        break;
        
      case FruitType.super_:
        snake.grow(PowerUpValues.superFruitPoints);
        break;
        
      case FruitType.poison:
        otherSnake.shrink(PowerUpValues.poisonFruitPenalty);
        break;
        
      case FruitType.ice:
        otherSnake.freeze();
        break;
        
      case FruitType.speed:
        snake.applySpeedBoost();
        _restartSnakeTimersIfNeeded();
        break;
    }
    
    notifyListeners();
  }

  /// Spawns a new fruit at a random position
  void _spawnFruit() {
    if (_gameState == null) return;
    
    // Find a valid position
    Position? position;
    int attempts = 0;
    
    while (position == null && attempts < 100) {
      final x = _random.nextInt(GridConstants.gridWidth);
      final y = _random.nextInt(GridConstants.gridHeight);
      final testPos = Position(x, y);
      
      // Check if position is free
      final isOccupied = _gameState!.snake1.occupies(testPos) ||
          _gameState!.snake2.occupies(testPos) ||
          _gameState!.fruits.any((f) => f.position == testPos);
      
      if (!isOccupied) {
        position = testPos;
      }
      attempts++;
    }
    
    if (position == null) return;
    
    // Determine fruit type
    FruitType type;
    if (_random.nextDouble() < PowerUpValues.specialFruitChance) {
      final specialTypes = [
        FruitType.super_,
        FruitType.poison,
        FruitType.ice,
        FruitType.speed,
      ];
      type = specialTypes[_random.nextInt(specialTypes.length)];
    } else {
      type = FruitType.normal;
    }
    
    _gameState!.fruits.add(Fruit(
      id: _uuid.v4(),
      position: position,
      type: type,
    ));
    
    notifyListeners();
  }

  /// Updates AI snake behavior
  void _updateAI() {
    if (_gameState == null || !_gameState!.isAiGame) return;
    
    final aiSnake = _gameState!.snake2;
    if (aiSnake.isFrozen) return;
    
    // Find nearest fruit
    Fruit? nearestFruit;
    int nearestDistance = 999999;
    
    for (final fruit in _gameState!.fruits) {
      final distance = aiSnake.head.distanceTo(fruit.position);
      if (distance < nearestDistance) {
        nearestDistance = distance;
        nearestFruit = fruit;
      }
    }
    
    if (nearestFruit == null) return;
    
    // Determine direction to fruit
    final dx = nearestFruit.position.x - aiSnake.head.x;
    final dy = nearestFruit.position.y - aiSnake.head.y;
    
    Direction? preferredDirection;
    
    // Handle wrap-around logic for shorter path
    final wrapDx = dx > GridConstants.gridWidth / 2 
        ? dx - GridConstants.gridWidth 
        : (dx < -GridConstants.gridWidth / 2 ? dx + GridConstants.gridWidth : dx);
    final wrapDy = dy > GridConstants.gridHeight / 2 
        ? dy - GridConstants.gridHeight 
        : (dy < -GridConstants.gridHeight / 2 ? dy + GridConstants.gridHeight : dy);
    
    if (wrapDx.abs() > wrapDy.abs()) {
      preferredDirection = wrapDx > 0 ? Direction.right : Direction.left;
    } else if (wrapDy != 0) {
      preferredDirection = wrapDy > 0 ? Direction.down : Direction.up;
    }
    
    if (preferredDirection != null && 
        !aiSnake.direction.isOpposite(preferredDirection)) {
      // Check if preferred direction would cause collision
      final nextPos = aiSnake.head.moveWithWrap(preferredDirection);
      
      if (!_wouldCollide(nextPos, aiSnake)) {
        aiSnake.changeDirection(preferredDirection);
        return;
      }
    }
    
    // Try other directions if preferred would cause collision
    final directions = [Direction.up, Direction.down, Direction.left, Direction.right];
    directions.shuffle(_random);
    
    for (final dir in directions) {
      if (aiSnake.direction.isOpposite(dir)) continue;
      
      final nextPos = aiSnake.head.moveWithWrap(dir);
      if (!_wouldCollide(nextPos, aiSnake)) {
        aiSnake.changeDirection(dir);
        return;
      }
    }
  }

  /// Checks if moving to a position would cause collision
  bool _wouldCollide(Position pos, Snake snake) {
    if (_gameState == null) return true;
    
    // Check self-collision (skip head)
    if (snake.body.skip(1).any((s) => s == pos)) return true;
    
    // Check collision with other snake
    final otherSnake = snake.playerId == 1 
        ? _gameState!.snake2 
        : _gameState!.snake1;
    
    if (otherSnake.body.any((s) => s == pos)) return true;
    
    return false;
  }

  /// Changes the local player's snake direction
  void changeDirection(Direction direction) {
    if (_gameState == null || _gameState!.status != GameStatus.playing) return;
    
    final snake = _localPlayerId == 1 
        ? _gameState!.snake1 
        : _gameState!.snake2;
    
    snake.changeDirection(direction);
    notifyListeners();
  }

  /// Pauses the game
  void pauseGame() {
    if (_gameState == null || _gameState!.status != GameStatus.playing) return;
    
    _gameState!.status = GameStatus.paused;
    _cancelTimers();
    notifyListeners();
  }

  /// Resumes a paused game
  void resumeGame() {
    if (_gameState == null || _gameState!.status != GameStatus.paused) return;
    
    _gameState!.status = GameStatus.playing;
    
    // Restart timers
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateGameTime();
    });
    _startSnakeTimers();
    _fruitTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_gameState!.fruits.length < PowerUpValues.maxFruitsOnScreen) {
        _spawnFruit();
      }
    });
    
    notifyListeners();
  }

  /// Ends the game
  void _endGame() {
    if (_gameState == null) return;
    
    _gameState!.status = GameStatus.finished;
    _gameState!.winnerId = _gameState!.determineWinner();
    
    _cancelTimers();
    onGameEnd?.call();
    notifyListeners();
  }

  /// Forces game to end (e.g., player quits)
  void forceEndGame() {
    _endGame();
  }

  /// Cancels all game timers
  void _cancelTimers() {
    _gameTimer?.cancel();
    _snake1Timer?.cancel();
    _snake2Timer?.cancel();
    _fruitTimer?.cancel();
    _gameTimer = null;
    _snake1Timer = null;
    _snake2Timer = null;
    _fruitTimer = null;
  }

  /// Resets the game state for a rematch
  void resetForRematch() {
    if (_gameState == null) return;
    
    _cancelTimers();
    
    _gameState!.snake1 = Snake.spawn(playerId: 1);
    _gameState!.snake2 = Snake.spawn(playerId: 2);
    _gameState!.fruits.clear();
    _gameState!.remainingTime = TimingConstants.gameDuration;
    _gameState!.winnerId = null;
    
    _startCountdown();
  }

  /// Cleans up and ends the current session
  void endSession() {
    _cancelTimers();
    _gameState = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}

