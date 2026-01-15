/// Snake Duel - Room Provider
/// 
/// Manages multiplayer room creation, joining, and real-time
/// synchronization between players.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Set up room management functionality
///   - Prepared Firebase integration structure

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/room.dart';
import '../models/game_state.dart';

/// Manages multiplayer room operations
class RoomProvider extends ChangeNotifier {
  Room? _currentRoom;
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _roomSubscription;
  StreamSubscription? _gameStateSubscription;
  
  /// Callbacks for room events
  VoidCallback? onPlayerJoined;
  VoidCallback? onPlayerLeft;
  VoidCallback? onGameStarted;
  void Function(GameState)? onGameStateUpdated;

  /// The current room
  Room? get currentRoom => _currentRoom;
  
  /// Whether room operation is in progress
  bool get isLoading => _isLoading;
  
  /// Last room error
  String? get error => _error;
  
  /// Whether user is in a room
  bool get isInRoom => _currentRoom != null;
  
  /// Whether the current user is the host
  bool get isHost => _currentRoom?.hostId == _currentUserId;
  
  /// Current user's ID (set from AuthProvider)
  String _currentUserId = '';
  String _currentUserName = '';
  
  /// Sets the current user info
  void setCurrentUser(String id, String name) {
    _currentUserId = id;
    _currentUserName = name;
  }

  /// Creates a new room
  Future<String?> createRoom() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final roomCode = Room.generateCode();
      
      _currentRoom = Room(
        code: roomCode,
        hostId: _currentUserId,
        hostName: _currentUserName,
      );
      
      // TODO: Save room to Firebase when configured
      // await _database.ref('rooms/$roomCode').set(_currentRoom!.toMap());
      
      // TODO: Listen for guest joining
      // _roomSubscription = _database.ref('rooms/$roomCode').onValue.listen((event) {
      //   if (event.snapshot.value != null) {
      //     final data = event.snapshot.value as Map<dynamic, dynamic>;
      //     _currentRoom = Room.fromMap(Map<String, dynamic>.from(data));
      //     if (_currentRoom!.isFull && _currentRoom!.guestId != null) {
      //       onPlayerJoined?.call();
      //     }
      //     notifyListeners();
      //   }
      // });
      
      _isLoading = false;
      notifyListeners();
      return roomCode;
      
    } catch (e) {
      _error = 'Failed to create room';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Joins an existing room by code
  Future<bool> joinRoom(String roomCode) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // TODO: Fetch room from Firebase when configured
      // final snapshot = await _database.ref('rooms/$roomCode').get();
      // if (!snapshot.exists) {
      //   _error = 'Room not found';
      //   _isLoading = false;
      //   notifyListeners();
      //   return false;
      // }
      // 
      // final data = snapshot.value as Map<dynamic, dynamic>;
      // _currentRoom = Room.fromMap(Map<String, dynamic>.from(data));
      // 
      // if (_currentRoom!.isFull) {
      //   _error = 'Room is full';
      //   _currentRoom = null;
      //   _isLoading = false;
      //   notifyListeners();
      //   return false;
      // }
      // 
      // // Update room with guest info
      // await _database.ref('rooms/$roomCode').update({
      //   'guestId': _currentUserId,
      //   'guestName': _currentUserName,
      // });
      // 
      // _currentRoom!.guestId = _currentUserId;
      // _currentRoom!.guestName = _currentUserName;
      
      // For demo without Firebase, create a mock room
      _currentRoom = Room(
        code: roomCode.toUpperCase(),
        hostId: 'host_demo',
        hostName: 'Host Player',
        guestId: _currentUserId,
        guestName: _currentUserName,
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
      
    } catch (e) {
      _error = 'Failed to join room';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Signals that the host is ready to start the game
  Future<void> startGame() async {
    if (_currentRoom == null || !isHost) return;
    
    try {
      _currentRoom!.gameStarted = true;
      
      // TODO: Update Firebase when configured
      // await _database.ref('rooms/${_currentRoom!.code}').update({
      //   'gameStarted': true,
      // });
      
      onGameStarted?.call();
      notifyListeners();
      
    } catch (e) {
      _error = 'Failed to start game';
      notifyListeners();
    }
  }

  /// Syncs game state to Firebase (called by host)
  Future<void> syncGameState(GameState state) async {
    if (_currentRoom == null || !isHost) return;
    
    try {
      // TODO: Update Firebase when configured
      // await _database.ref('rooms/${_currentRoom!.code}/gameState').set(state.toMap());
      
    } catch (e) {
      // Handle sync error silently to not interrupt gameplay
      debugPrint('Failed to sync game state: $e');
    }
  }

  /// Sends local player's snake direction to Firebase
  Future<void> sendDirection(String direction) async {
    if (_currentRoom == null) return;
    
    try {
      // TODO: Update Firebase when configured
      // final key = isHost ? 'player1Direction' : 'player2Direction';
      // await _database.ref('rooms/${_currentRoom!.code}/input/$key').set(direction);
      
    } catch (e) {
      debugPrint('Failed to send direction: $e');
    }
  }

  /// Leaves the current room
  Future<void> leaveRoom() async {
    if (_currentRoom == null) return;
    
    try {
      // Cancel subscriptions
      await _roomSubscription?.cancel();
      await _gameStateSubscription?.cancel();
      _roomSubscription = null;
      _gameStateSubscription = null;
      
      // TODO: Update Firebase when configured
      // if (isHost) {
      //   // Delete the room
      //   await _database.ref('rooms/${_currentRoom!.code}').remove();
      // } else {
      //   // Remove guest from room
      //   await _database.ref('rooms/${_currentRoom!.code}').update({
      //     'guestId': null,
      //     'guestName': null,
      //   });
      // }
      
      _currentRoom = null;
      onPlayerLeft?.call();
      notifyListeners();
      
    } catch (e) {
      _error = 'Failed to leave room';
      notifyListeners();
    }
  }

  /// Clears any error state
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    _gameStateSubscription?.cancel();
    super.dispose();
  }
}

