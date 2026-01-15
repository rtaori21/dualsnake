/// Snake Duel - Authentication Provider
/// 
/// Manages user authentication state including guest login,
/// Google Sign-In, and profile management.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Set up guest login functionality
///   - Prepared Google Sign-In integration

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player.dart';

/// Manages authentication and player profile
class AuthProvider extends ChangeNotifier {
  Player? _currentPlayer;
  bool _isLoading = false;
  String? _error;

  /// The currently logged in player
  Player? get currentPlayer => _currentPlayer;
  
  /// Whether authentication is in progress
  bool get isLoading => _isLoading;
  
  /// Last authentication error
  String? get error => _error;
  
  /// Whether a user is logged in
  bool get isLoggedIn => _currentPlayer != null;

  /// Initializes the auth provider and checks for existing session
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('playerId');
      final playerName = prefs.getString('playerName');
      final isGuest = prefs.getBool('isGuest') ?? true;
      final wins = prefs.getInt('wins') ?? 0;
      final highScore = prefs.getInt('highScore') ?? 0;
      final gamesPlayed = prefs.getInt('gamesPlayed') ?? 0;

      if (playerId != null) {
        _currentPlayer = Player(
          id: playerId,
          displayName: playerName ?? 'Guest${playerId.substring(0, 4).toUpperCase()}',
          isGuest: isGuest,
          wins: wins,
          highScore: highScore,
          gamesPlayed: gamesPlayed,
        );
      }
    } catch (e) {
      _error = 'Failed to load saved session';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Signs in as a guest user
  Future<void> signInAsGuest() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final uuid = const Uuid();
      final playerId = uuid.v4();
      
      _currentPlayer = Player.guest(playerId);
      
      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('playerId', playerId);
      await prefs.setString('playerName', _currentPlayer!.displayName);
      await prefs.setBool('isGuest', true);
      
    } catch (e) {
      _error = 'Failed to create guest account';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Signs in with Google (Firebase Auth)
  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // TODO: Implement Google Sign-In when Firebase is configured
      // final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      // if (googleUser == null) {
      //   _error = 'Google Sign-In cancelled';
      //   return;
      // }
      // 
      // final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      // final credential = GoogleAuthProvider.credential(
      //   accessToken: googleAuth.accessToken,
      //   idToken: googleAuth.idToken,
      // );
      // 
      // final userCredential = await _auth.signInWithCredential(credential);
      // _currentPlayer = Player(
      //   id: userCredential.user!.uid,
      //   displayName: googleUser.displayName ?? 'Player',
      //   email: googleUser.email,
      //   photoUrl: googleUser.photoUrl,
      //   isGuest: false,
      // );
      
      // For now, fall back to guest sign-in
      await signInAsGuest();
      
    } catch (e) {
      _error = 'Failed to sign in with Google';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the player's display name
  Future<void> updateDisplayName(String name) async {
    if (_currentPlayer == null) return;
    
    _currentPlayer!.displayName = name;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('playerName', name);
    
    notifyListeners();
  }

  /// Updates player stats after a game
  Future<void> updateStats({
    required int score,
    required bool won,
    required int fruitsCollected,
  }) async {
    if (_currentPlayer == null) return;
    
    _currentPlayer!.updateStats(
      score: score,
      won: won,
      fruitsCollected: fruitsCollected,
    );
    
    // Save stats locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('wins', _currentPlayer!.wins);
    await prefs.setInt('highScore', _currentPlayer!.highScore);
    await prefs.setInt('gamesPlayed', _currentPlayer!.gamesPlayed);
    
    // TODO: Sync to Firebase when configured
    
    notifyListeners();
  }

  /// Signs out the current user
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Sign out from Firebase when configured
      // await _auth.signOut();
      // await _googleSignIn.signOut();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      _currentPlayer = null;
    } catch (e) {
      _error = 'Failed to sign out';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears any error state
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

