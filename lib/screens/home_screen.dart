/// Snake Duel - Home Screen
/// 
/// Main menu with options to play vs AI, create/join multiplayer rooms,
/// view profile, and access settings.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created animated home screen with game mode buttons
///   - Added profile display and settings access

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/game_provider.dart';
import '../providers/room_provider.dart';
import '../widgets/neon_button.dart';
import '../widgets/animated_background.dart';
import 'game_screen.dart';
import 'lobby_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

/// Main home screen with game mode selection
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  
  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeController.forward();
    _slideController.forward();
    
    // Check if guest sign-in is needed
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isLoggedIn) {
      await authProvider.signInAsGuest();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _startSinglePlayer() {
    final gameProvider = context.read<GameProvider>();
    gameProvider.startSinglePlayerGame();
    
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
            const GameScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _createRoom() async {
    final authProvider = context.read<AuthProvider>();
    final roomProvider = context.read<RoomProvider>();
    
    if (authProvider.currentPlayer != null) {
      roomProvider.setCurrentUser(
        authProvider.currentPlayer!.id,
        authProvider.currentPlayer!.displayName,
      );
    }
    
    final roomCode = await roomProvider.createRoom();
    
    if (roomCode != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LobbyScreen(
            roomCode: roomCode,
            isHost: true,
          ),
        ),
      );
    }
  }

  void _showJoinDialog() {
    showDialog(
      context: context,
      builder: (context) => _JoinRoomDialog(
        onJoin: (code) => _joinRoom(code),
      ),
    );
  }

  void _joinRoom(String code) async {
    final authProvider = context.read<AuthProvider>();
    final roomProvider = context.read<RoomProvider>();
    
    if (authProvider.currentPlayer != null) {
      roomProvider.setCurrentUser(
        authProvider.currentPlayer!.id,
        authProvider.currentPlayer!.displayName,
      );
    }
    
    final success = await roomProvider.joinRoom(code);
    
    if (success && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LobbyScreen(
            roomCode: code,
            isHost: false,
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(roomProvider.error ?? 'Failed to join room'),
          backgroundColor: GameColors.danger,
        ),
      );
    }
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated background
          const AnimatedBackground(),
          
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Top bar with profile
                  FadeTransition(
                    opacity: _fadeController,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Consumer<AuthProvider>(
                            builder: (context, auth, child) {
                              return GestureDetector(
                                onTap: _openProfile,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: GameColors.neonGreen.withOpacity(0.5),
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.person,
                                        color: GameColors.neonGreen,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        auth.currentPlayer?.displayName ?? 'Guest',
                                        style: const TextStyle(
                                          color: GameColors.textPrimary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.settings,
                              color: GameColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Title
                  FadeTransition(
                    opacity: _fadeController,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, -0.5),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: _slideController,
                        curve: Curves.easeOut,
                      )),
                      child: Column(
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                GameColors.neonGreen,
                                GameColors.neonPink,
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'SNAKE',
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                GameColors.neonPink,
                                GameColors.neonBlue,
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'DUEL',
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 60),
                  
                  // Menu buttons
                  _buildMenuButtons(),
                  
                  const Spacer(),
                  
                  // Version info
                  FadeTransition(
                    opacity: _fadeController,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Text(
                        'v1.0.0',
                        style: TextStyle(
                          color: GameColors.textSecondary.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButtons() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.5),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeOut,
      )),
      child: FadeTransition(
        opacity: _fadeController,
        child: Column(
          children: [
            // Play vs AI
            NeonButton(
              text: 'PLAY VS AI',
              icon: Icons.smart_toy,
              color: GameColors.neonGreen,
              onPressed: _startSinglePlayer,
            ),
            const SizedBox(height: 16),
            
            // Create Room
            NeonButton(
              text: 'CREATE ROOM',
              icon: Icons.add_circle_outline,
              color: GameColors.neonPink,
              onPressed: _createRoom,
            ),
            const SizedBox(height: 16),
            
            // Join Room
            NeonButton(
              text: 'JOIN ROOM',
              icon: Icons.login,
              color: GameColors.neonBlue,
              onPressed: _showJoinDialog,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog for entering room code to join
class _JoinRoomDialog extends StatefulWidget {
  final Function(String) onJoin;

  const _JoinRoomDialog({required this.onJoin});

  @override
  State<_JoinRoomDialog> createState() => _JoinRoomDialogState();
}

class _JoinRoomDialogState extends State<_JoinRoomDialog> {
  final _controller = TextEditingController();
  String _error = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim().toUpperCase();
    
    if (code.length != 6) {
      setState(() {
        _error = 'Room code must be 6 characters';
      });
      return;
    }
    
    Navigator.of(context).pop();
    widget.onJoin(code);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: GameColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: GameColors.neonBlue, width: 2),
      ),
      title: const Text(
        'JOIN ROOM',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: GameColors.neonBlue,
          letterSpacing: 2,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            maxLength: 6,
            style: const TextStyle(
              fontSize: 24,
              letterSpacing: 8,
              color: GameColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'XXXXXX',
              hintStyle: TextStyle(
                color: GameColors.textSecondary.withOpacity(0.3),
                letterSpacing: 8,
              ),
              counterText: '',
              errorText: _error.isNotEmpty ? _error : null,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'CANCEL',
            style: TextStyle(color: GameColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: GameColors.neonBlue,
          ),
          child: const Text('JOIN'),
        ),
      ],
    );
  }
}

