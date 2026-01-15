/// Snake Duel - Game State Model
/// 
/// Represents the complete state of a game including both snakes,
/// all fruits, timer, and game status.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created GameState class
///   - Added game status enum

import 'snake.dart';
import 'fruit.dart';

/// Possible states of the game
enum GameStatus {
  /// Waiting for players to join
  waiting,
  
  /// Countdown before game starts
  countdown,
  
  /// Game is in progress
  playing,
  
  /// Game is paused
  paused,
  
  /// Game has ended
  finished,
}

/// Represents the complete state of a game
class GameState {
  /// Current game status
  GameStatus status;
  
  /// Player 1's snake
  Snake snake1;
  
  /// Player 2's snake (could be AI)
  Snake snake2;
  
  /// All active fruits on the grid
  List<Fruit> fruits;
  
  /// Remaining time in seconds
  int remainingTime;
  
  /// Whether this is a single player game (vs AI)
  bool isAiGame;
  
  /// The room ID (for multiplayer)
  String? roomId;
  
  /// Whether this device is the host
  bool isHost;
  
  /// Winner player ID (null if game not finished or tie)
  int? winnerId;

  GameState({
    required this.status,
    required this.snake1,
    required this.snake2,
    required this.fruits,
    required this.remainingTime,
    this.isAiGame = false,
    this.roomId,
    this.isHost = true,
    this.winnerId,
  });

  /// Creates a new game state for single player
  factory GameState.singlePlayer() {
    return GameState(
      status: GameStatus.countdown,
      snake1: Snake.spawn(playerId: 1),
      snake2: Snake.spawn(playerId: 2),
      fruits: [],
      remainingTime: 180,
      isAiGame: true,
      isHost: true,
    );
  }

  /// Creates a new game state for multiplayer
  factory GameState.multiplayer({
    required String roomId,
    required bool isHost,
  }) {
    return GameState(
      status: GameStatus.waiting,
      snake1: Snake.spawn(playerId: 1),
      snake2: Snake.spawn(playerId: 2),
      fruits: [],
      remainingTime: 180,
      isAiGame: false,
      roomId: roomId,
      isHost: isHost,
    );
  }

  /// Creates a game state from a map (for Firebase serialization)
  factory GameState.fromMap(Map<String, dynamic> map) {
    return GameState(
      status: GameStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => GameStatus.waiting,
      ),
      snake1: Snake.fromMap(map['snake1'] as Map<String, dynamic>),
      snake2: Snake.fromMap(map['snake2'] as Map<String, dynamic>),
      fruits: (map['fruits'] as List?)
          ?.map((f) => Fruit.fromMap(f as Map<String, dynamic>))
          .toList() ?? [],
      remainingTime: map['remainingTime'] as int,
      isAiGame: map['isAiGame'] as bool? ?? false,
      roomId: map['roomId'] as String?,
      isHost: map['isHost'] as bool? ?? true,
      winnerId: map['winnerId'] as int?,
    );
  }

  /// Converts game state to a map (for Firebase serialization)
  Map<String, dynamic> toMap() {
    return {
      'status': status.name,
      'snake1': snake1.toMap(),
      'snake2': snake2.toMap(),
      'fruits': fruits.map((f) => f.toMap()).toList(),
      'remainingTime': remainingTime,
      'isAiGame': isAiGame,
      'roomId': roomId,
      'isHost': isHost,
      'winnerId': winnerId,
    };
  }

  /// Gets the local player's snake
  Snake getLocalSnake(int localPlayerId) {
    return localPlayerId == 1 ? snake1 : snake2;
  }

  /// Gets the opponent's snake
  Snake getOpponentSnake(int localPlayerId) {
    return localPlayerId == 1 ? snake2 : snake1;
  }

  /// Determines the winner based on current scores
  int? determineWinner() {
    if (snake1.length > snake2.length) {
      return 1;
    } else if (snake2.length > snake1.length) {
      return 2;
    }
    return null; // Tie
  }

  /// Returns formatted time string (MM:SS)
  String get formattedTime {
    final minutes = remainingTime ~/ 60;
    final seconds = remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Creates a copy of this game state
  GameState copy() {
    return GameState(
      status: status,
      snake1: Snake(
        playerId: snake1.playerId,
        body: List.from(snake1.body),
        direction: snake1.direction,
        isFrozen: snake1.isFrozen,
        hasSpeedBoost: snake1.hasSpeedBoost,
        isInvincible: snake1.isInvincible,
      ),
      snake2: Snake(
        playerId: snake2.playerId,
        body: List.from(snake2.body),
        direction: snake2.direction,
        isFrozen: snake2.isFrozen,
        hasSpeedBoost: snake2.hasSpeedBoost,
        isInvincible: snake2.isInvincible,
      ),
      fruits: List.from(fruits),
      remainingTime: remainingTime,
      isAiGame: isAiGame,
      roomId: roomId,
      isHost: isHost,
      winnerId: winnerId,
    );
  }

  @override
  String toString() {
    return 'GameState(status: $status, P1: ${snake1.length}, P2: ${snake2.length}, time: $formattedTime)';
  }
}

