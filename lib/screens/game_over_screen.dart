/// Snake Duel - Game Over Screen
/// 
/// Displays final scores, winner announcement, and options
/// for rematch or returning to the main menu.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created game over screen with animated results
///   - Added rematch and exit options

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/neon_button.dart';
import '../widgets/animated_background.dart';
import 'game_screen.dart';
import 'home_screen.dart';

/// Game over screen with results and options
class GameOverScreen extends StatefulWidget {
  const GameOverScreen({super.key});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _scaleController,
        curve: Curves.elasticOut,
      ),
    );
    
    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      _fadeController.forward();
    });
    
    // Update player stats
    _updateStats();
  }

  void _updateStats() {
    final gameProvider = context.read<GameProvider>();
    final authProvider = context.read<AuthProvider>();
    final state = gameProvider.gameState;
    
    if (state != null) {
      final localSnake = state.getLocalSnake(gameProvider.localPlayerId);
      final won = state.winnerId == gameProvider.localPlayerId;
      
      authProvider.updateStats(
        score: localSnake.length,
        won: won,
        fruitsCollected: localSnake.length - 3, // Subtract initial length
      );
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _rematch() {
    final gameProvider = context.read<GameProvider>();
    gameProvider.resetForRematch();
    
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

  void _exitToMenu() {
    final gameProvider = context.read<GameProvider>();
    gameProvider.endSession();
    
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Consumer<GameProvider>(
                builder: (context, gameProvider, child) {
                  final state = gameProvider.gameState;
                  if (state == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  final winnerId = state.winnerId;
                  final isTie = winnerId == null;
                  final localWon = winnerId == gameProvider.localPlayerId;
                  
                  return Column(
                    children: [
                      const Spacer(),
                      
                      // Result announcement
                      ScaleTransition(
                        scale: _scaleAnimation,
                        child: Column(
                          children: [
                            // Trophy/icon
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isTie
                                      ? GameColors.neonYellow
                                      : localWon
                                          ? GameColors.neonGreen
                                          : GameColors.neonPink,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isTie
                                        ? GameColors.neonYellow
                                        : localWon
                                            ? GameColors.neonGreen
                                            : GameColors.neonPink)
                                        .withOpacity(0.5),
                                    blurRadius: 30,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: Icon(
                                isTie
                                    ? Icons.balance
                                    : localWon
                                        ? Icons.emoji_events
                                        : Icons.sentiment_dissatisfied,
                                size: 60,
                                color: isTie
                                    ? GameColors.neonYellow
                                    : localWon
                                        ? GameColors.neonGreen
                                        : GameColors.neonPink,
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Result text
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: isTie
                                    ? [GameColors.neonYellow, GameColors.neonOrange]
                                    : localWon
                                        ? [GameColors.neonGreen, GameColors.neonBlue]
                                        : [GameColors.neonPink, GameColors.danger],
                              ).createShader(bounds),
                              child: Text(
                                isTie
                                    ? "IT'S A TIE!"
                                    : localWon
                                        ? 'YOU WIN!'
                                        : 'YOU LOSE',
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 4,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 60),
                      
                      // Score cards
                      FadeTransition(
                        opacity: _fadeController,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildScoreCard(
                              label: 'PLAYER 1',
                              score: state.snake1.length,
                              isWinner: state.winnerId == 1,
                              color: GameColors.player1,
                              isLocal: gameProvider.localPlayerId == 1,
                            ),
                            _buildScoreCard(
                              label: state.isAiGame ? 'AI' : 'PLAYER 2',
                              score: state.snake2.length,
                              isWinner: state.winnerId == 2,
                              color: GameColors.player2,
                              isLocal: gameProvider.localPlayerId == 2,
                            ),
                          ],
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Action buttons
                      FadeTransition(
                        opacity: _fadeController,
                        child: Column(
                          children: [
                            NeonButton(
                              text: 'REMATCH',
                              icon: Icons.replay,
                              color: GameColors.neonGreen,
                              onPressed: _rematch,
                            ),
                            const SizedBox(height: 16),
                            NeonButton(
                              text: 'EXIT TO MENU',
                              icon: Icons.home,
                              color: GameColors.neonPink,
                              onPressed: _exitToMenu,
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard({
    required String label,
    required int score,
    required bool isWinner,
    required Color color,
    required bool isLocal,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GameColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isWinner ? color : GameColors.gridLine,
          width: isWinner ? 3 : 1,
        ),
        boxShadow: isWinner
            ? [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: GameColors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
              if (isLocal) ...[
                const SizedBox(width: 4),
                Text(
                  '(YOU)',
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            score.toString(),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: isWinner ? color : GameColors.textPrimary,
            ),
          ),
          if (isWinner) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'WINNER',
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

