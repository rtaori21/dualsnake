/// Snake Duel - Pause Menu Widget
/// 
/// Displays pause menu with options to resume or quit the game.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created pause menu with resume and quit options

import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'neon_button.dart';

/// Pause menu dialog
class PauseMenu extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onQuit;

  const PauseMenu({
    super.key,
    required this.onResume,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: GameColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: GameColors.neonBlue,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: GameColors.neonBlue.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pause icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: GameColors.neonBlue,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.pause,
                color: GameColors.neonBlue,
                size: 40,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Title
            const Text(
              'PAUSED',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: GameColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Resume button
            NeonButton(
              text: 'RESUME',
              icon: Icons.play_arrow,
              color: GameColors.neonGreen,
              onPressed: onResume,
            ),
            
            const SizedBox(height: 16),
            
            // Quit button
            NeonButton(
              text: 'QUIT GAME',
              icon: Icons.exit_to_app,
              color: GameColors.danger,
              onPressed: () {
                _showQuitConfirmation(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showQuitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GameColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: GameColors.danger,
            width: 2,
          ),
        ),
        title: const Text(
          'QUIT GAME?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameColors.danger,
            letterSpacing: 2,
          ),
        ),
        content: const Text(
          'Are you sure you want to quit?\nYour progress will be lost.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameColors.textSecondary,
          ),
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
            onPressed: () {
              Navigator.of(context).pop(); // Close confirmation
              Navigator.of(context).pop(); // Close pause menu
              onQuit();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GameColors.danger,
            ),
            child: const Text('QUIT'),
          ),
        ],
      ),
    );
  }
}

