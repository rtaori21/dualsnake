/// Snake Duel - Lobby Screen
/// 
/// Waiting room for multiplayer games. Displays room code,
/// connected players, and start button for host.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created lobby screen with room code display
///   - Added player status indicators

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/room_provider.dart';
import '../providers/game_provider.dart';
import '../widgets/animated_background.dart';
import '../widgets/neon_button.dart';
import 'game_screen.dart';

/// Multiplayer lobby screen
class LobbyScreen extends StatefulWidget {
  final String roomCode;
  final bool isHost;

  const LobbyScreen({
    super.key,
    required this.roomCode,
    required this.isHost,
  });

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    // Set up room provider callbacks
    final roomProvider = context.read<RoomProvider>();
    roomProvider.onPlayerJoined = _onPlayerJoined;
    roomProvider.onGameStarted = _onGameStarted;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onPlayerJoined() {
    setState(() {});
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Player 2 has joined!'),
        backgroundColor: GameColors.success,
      ),
    );
  }

  void _onGameStarted() {
    _startGame();
  }

  void _copyRoomCode() {
    Clipboard.setData(ClipboardData(text: widget.roomCode));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Room code copied to clipboard'),
        backgroundColor: GameColors.neonGreen,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _startGame() {
    final roomProvider = context.read<RoomProvider>();
    final gameProvider = context.read<GameProvider>();
    
    if (widget.isHost) {
      roomProvider.startGame();
    }
    
    gameProvider.startMultiplayerGame(
      roomId: widget.roomCode,
      isHost: widget.isHost,
    );
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
            const GameScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _leaveRoom() async {
    final roomProvider = context.read<RoomProvider>();
    await roomProvider.leaveRoom();
    
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _leaveRoom();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            const AnimatedBackground(),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Back button
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        onPressed: _leaveRoom,
                        icon: const Icon(
                          Icons.arrow_back,
                          color: GameColors.textPrimary,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Title
                    Text(
                      widget.isHost ? 'YOUR ROOM' : 'JOINED ROOM',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: GameColors.textSecondary,
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Room code display
                    GestureDetector(
                      onTap: _copyRoomCode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: GameColors.neonGreen,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: GameColors.neonGreen.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.roomCode,
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 12,
                                color: GameColors.neonGreen,
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Icon(
                              Icons.copy,
                              color: GameColors.neonGreen,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Text(
                      'Tap to copy code',
                      style: TextStyle(
                        color: GameColors.textSecondary.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                    
                    const SizedBox(height: 60),
                    
                    // Players
                    _buildPlayersList(),
                    
                    const Spacer(),
                    
                    // Start button (host only)
                    Consumer<RoomProvider>(
                      builder: (context, roomProvider, child) {
                        final room = roomProvider.currentRoom;
                        final canStart = widget.isHost && 
                            (room?.isFull ?? false);
                        
                        if (widget.isHost) {
                          return NeonButton(
                            text: 'START GAME',
                            icon: Icons.play_arrow,
                            color: GameColors.neonGreen,
                            onPressed: canStart ? _startGame : null,
                          );
                        }
                        
                        // For guest, show waiting message
                        return AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: 0.5 + 0.5 * _pulseController.value,
                              child: const Text(
                                'Waiting for host to start...',
                                style: TextStyle(
                                  color: GameColors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayersList() {
    return Consumer<RoomProvider>(
      builder: (context, roomProvider, child) {
        final room = roomProvider.currentRoom;
        
        return Column(
          children: [
            // Player 1 (Host)
            _buildPlayerCard(
              name: room?.hostName ?? 'Host',
              isConnected: true,
              isHost: true,
              playerNumber: 1,
              color: GameColors.player1,
            ),
            
            const SizedBox(height: 16),
            
            // Player 2 (Guest)
            _buildPlayerCard(
              name: room?.guestName ?? 'Waiting...',
              isConnected: room?.isFull ?? false,
              isHost: false,
              playerNumber: 2,
              color: GameColors.player2,
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlayerCard({
    required String name,
    required bool isConnected,
    required bool isHost,
    required int playerNumber,
    required Color color,
  }) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final glowOpacity = isConnected 
            ? 0.3 + 0.2 * _pulseController.value 
            : 0.1;
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: GameColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isConnected 
                  ? color.withOpacity(0.8) 
                  : GameColors.gridLine,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(glowOpacity),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            children: [
              // Player icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isConnected 
                      ? color.withOpacity(0.2) 
                      : GameColors.gridLine,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: isConnected
                      ? Icon(
                          Icons.person,
                          color: color,
                          size: 28,
                        )
                      : const Icon(
                          Icons.hourglass_empty,
                          color: GameColors.textSecondary,
                          size: 28,
                        ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Player info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'PLAYER $playerNumber',
                          style: TextStyle(
                            color: GameColors.textSecondary,
                            fontSize: 12,
                            letterSpacing: 2,
                          ),
                        ),
                        if (isHost) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: GameColors.neonGreen.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'HOST',
                              style: TextStyle(
                                color: GameColors.neonGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: TextStyle(
                        color: isConnected 
                            ? GameColors.textPrimary 
                            : GameColors.textSecondary.withOpacity(0.5),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Status indicator
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isConnected 
                      ? GameColors.success 
                      : GameColors.textSecondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: isConnected
                      ? [
                          BoxShadow(
                            color: GameColors.success.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

