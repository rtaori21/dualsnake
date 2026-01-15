/// Snake Duel - Game Screen
/// 
/// Main gameplay screen with the Flame game canvas, score display,
/// timer, and touch controls for snake movement.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created game screen with Flame integration
///   - Added HUD for scores and timer

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../config/constants.dart';
import '../game/snake_duel_game.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../widgets/game_hud.dart';
import '../widgets/countdown_overlay.dart';
import '../widgets/pause_menu.dart';
import 'game_over_screen.dart';

/// Main game screen with Flame game and HUD
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SnakeDuelGame _game;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    
    // Set up game provider callbacks
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameProvider = context.read<GameProvider>();
      gameProvider.onGameEnd = _onGameEnd;
      
      setState(() {
        _game = SnakeDuelGame(gameProvider: gameProvider);
        _isInitialized = true;
      });
    });
  }

  void _onGameEnd() {
    if (!mounted) return;
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
            const GameOverScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _showPauseMenu() {
    final gameProvider = context.read<GameProvider>();
    gameProvider.pauseGame();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PauseMenu(
        onResume: () {
          Navigator.of(context).pop();
          gameProvider.resumeGame();
        },
        onQuit: () {
          Navigator.of(context).pop();
          gameProvider.endSession();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showPauseMenu();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                GameColors.background,
                GameColors.gridBackground,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // HUD
                Consumer<GameProvider>(
                  builder: (context, gameProvider, child) {
                    final state = gameProvider.gameState;
                    if (state == null) {
                      return const SizedBox(height: 80);
                    }
                    
                    return GameHUD(
                      player1Score: state.snake1.length,
                      player2Score: state.snake2.length,
                      timeRemaining: state.formattedTime,
                      onPause: _showPauseMenu,
                    );
                  },
                ),
                
                // Game area
                Expanded(
                  child: Stack(
                    children: [
                      // Flame game
                      if (_isInitialized)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: GameWidget(
                            game: _game,
                            loadingBuilder: (context) => const Center(
                              child: CircularProgressIndicator(
                                color: GameColors.neonGreen,
                              ),
                            ),
                          ),
                        ),
                      
                      // Countdown overlay
                      Consumer<GameProvider>(
                        builder: (context, gameProvider, child) {
                          final state = gameProvider.gameState;
                          if (state?.status == GameStatus.countdown) {
                            return CountdownOverlay(
                              value: gameProvider.countdownValue,
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                ),
                
                // Bottom padding for gesture area and potential ad
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

