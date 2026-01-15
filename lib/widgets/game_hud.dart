/// Snake Duel - Game HUD Widget
/// 
/// Displays the in-game heads-up display with scores,
/// timer, and pause button.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created HUD with player scores and timer

import 'package:flutter/material.dart';
import '../config/theme.dart';

/// In-game heads-up display
class GameHUD extends StatelessWidget {
  final int player1Score;
  final int player2Score;
  final String timeRemaining;
  final VoidCallback onPause;

  const GameHUD({
    super.key,
    required this.player1Score,
    required this.player2Score,
    required this.timeRemaining,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: GameColors.surface.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(
            color: GameColors.gridLine,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Player 1 score
          Expanded(
            child: _buildScoreDisplay(
              label: 'P1',
              score: player1Score,
              color: GameColors.player1,
              alignment: CrossAxisAlignment.start,
            ),
          ),
          
          // Timer
          _buildTimer(),
          
          // Player 2 score
          Expanded(
            child: _buildScoreDisplay(
              label: 'P2',
              score: player2Score,
              color: GameColors.player2,
              alignment: CrossAxisAlignment.end,
            ),
          ),
          
          // Pause button
          const SizedBox(width: 8),
          IconButton(
            onPressed: onPause,
            icon: const Icon(
              Icons.pause_circle_outline,
              color: GameColors.textSecondary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreDisplay({
    required String label,
    required int score,
    required Color color,
    required CrossAxisAlignment alignment,
  }) {
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: GameColors.textSecondary,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          score.toString().padLeft(2, '0'),
          style: TextStyle(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTimer() {
    // Parse time to check if running low
    final parts = timeRemaining.split(':');
    final seconds = int.tryParse(parts[0]) ?? 0 * 60 + (int.tryParse(parts[1]) ?? 0);
    final isLow = seconds <= 30;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isLow 
            ? GameColors.danger.withOpacity(0.1) 
            : GameColors.gridBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isLow ? GameColors.danger : GameColors.gridLine,
          width: isLow ? 2 : 1,
        ),
        boxShadow: isLow
            ? [
                BoxShadow(
                  color: GameColors.danger.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer,
            color: isLow ? GameColors.danger : GameColors.textSecondary,
            size: 16,
          ),
          const SizedBox(height: 2),
          Text(
            timeRemaining,
            style: TextStyle(
              color: isLow ? GameColors.danger : GameColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

