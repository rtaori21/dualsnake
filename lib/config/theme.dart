/// Snake Duel - Theme Configuration
/// 
/// Defines the visual theme for the entire application including colors,
/// typography, and component styles. Uses a neon-arcade aesthetic.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created dark neon theme with vibrant accent colors
///   - Defined color palette for game elements

import 'package:flutter/material.dart';

/// Custom color palette for Snake Duel
class GameColors {
  // Primary colors
  static const Color background = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFF252542);
  
  // Neon accent colors
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color neonPink = Color(0xFFFF1493);
  static const Color neonBlue = Color(0xFF00BFFF);
  static const Color neonYellow = Color(0xFFFFFF00);
  static const Color neonOrange = Color(0xFFFF6B00);
  
  // Player colors
  static const Color player1 = Color(0xFF39FF14); // Neon Green
  static const Color player2 = Color(0xFFFF1493); // Neon Pink
  
  // Fruit colors
  static const Color normalFruit = Color(0xFFFF4444);    // Red
  static const Color superFruit = Color(0xFFFFD700);     // Gold
  static const Color poisonFruit = Color(0xFF9400D3);    // Purple
  static const Color iceFruit = Color(0xFF00CED1);       // Cyan
  static const Color speedFruit = Color(0xFFFFFF00);     // Yellow
  
  // UI colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color buttonPrimary = Color(0xFF39FF14);
  static const Color buttonSecondary = Color(0xFFFF1493);
  static const Color danger = Color(0xFFFF4444);
  static const Color success = Color(0xFF39FF14);
  
  // Grid colors
  static const Color gridLine = Color(0xFF2A2A4A);
  static const Color gridBackground = Color(0xFF0A0A14);
}

/// Theme configuration for the app
class SnakeDuelTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: GameColors.background,
      primaryColor: GameColors.neonGreen,
      colorScheme: const ColorScheme.dark(
        primary: GameColors.neonGreen,
        secondary: GameColors.neonPink,
        surface: GameColors.surface,
        background: GameColors.background,
        error: GameColors.danger,
      ),
      fontFamily: 'Orbitron',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: GameColors.textPrimary,
          letterSpacing: 4,
        ),
        displayMedium: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: GameColors.textPrimary,
          letterSpacing: 3,
        ),
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: GameColors.textPrimary,
          letterSpacing: 2,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: GameColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: GameColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: GameColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: GameColors.textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: GameColors.neonGreen,
          foregroundColor: GameColors.background,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: GameColors.neonGreen,
          side: const BorderSide(color: GameColors.neonGreen, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: GameColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: GameColors.neonGreen),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: GameColors.gridLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: GameColors.neonGreen, width: 2),
        ),
        labelStyle: const TextStyle(color: GameColors.textSecondary),
        hintStyle: const TextStyle(color: GameColors.textSecondary),
      ),
      cardTheme: CardTheme(
        color: GameColors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      iconTheme: const IconThemeData(
        color: GameColors.neonGreen,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Orbitron',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

