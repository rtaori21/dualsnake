/// Snake Duel - Room Model
/// 
/// Represents a multiplayer game room with its code, players,
/// and connection status.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created Room class for multiplayer sessions

import 'dart:math';
import '../config/constants.dart';

/// Represents a multiplayer game room
class Room {
  /// Unique room code (6 characters)
  final String code;
  
  /// Host player ID
  final String hostId;
  
  /// Host player display name
  String hostName;
  
  /// Guest player ID (null if not joined)
  String? guestId;
  
  /// Guest player display name
  String? guestName;
  
  /// Whether the room is full
  bool get isFull => guestId != null;
  
  /// Room creation time
  final DateTime createdAt;
  
  /// Whether the game has started
  bool gameStarted;
  
  /// Current game state (synchronized)
  Map<String, dynamic>? gameState;

  Room({
    required this.code,
    required this.hostId,
    required this.hostName,
    this.guestId,
    this.guestName,
    DateTime? createdAt,
    this.gameStarted = false,
    this.gameState,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Generates a random room code
  static String generateCode() {
    final random = Random();
    final buffer = StringBuffer();
    
    for (int i = 0; i < RoomConfig.roomCodeLength; i++) {
      final index = random.nextInt(RoomConfig.roomCodeChars.length);
      buffer.write(RoomConfig.roomCodeChars[index]);
    }
    
    return buffer.toString();
  }

  /// Creates a room from a map (for Firebase serialization)
  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      code: map['code'] as String,
      hostId: map['hostId'] as String,
      hostName: map['hostName'] as String,
      guestId: map['guestId'] as String?,
      guestName: map['guestName'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      gameStarted: map['gameStarted'] as bool? ?? false,
      gameState: map['gameState'] as Map<String, dynamic>?,
    );
  }

  /// Converts room to a map (for Firebase serialization)
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'hostId': hostId,
      'hostName': hostName,
      'guestId': guestId,
      'guestName': guestName,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'gameStarted': gameStarted,
      'gameState': gameState,
    };
  }

  /// Checks if the room has expired
  bool get isExpired {
    final expiryTime = createdAt.add(
      Duration(minutes: RoomConfig.roomExpiryMinutes),
    );
    return DateTime.now().isAfter(expiryTime);
  }

  @override
  String toString() => 'Room($code, host: $hostName, guest: $guestName)';
}

