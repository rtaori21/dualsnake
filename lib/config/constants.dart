/// Snake Duel - Game Constants
/// 
/// Defines all game configuration constants including grid size,
/// timing values, power-up effects, and gameplay rules.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Defined grid and timing constants
///   - Set up power-up configurations
///   - Established spawn positions

/// Grid and display constants
class GridConstants {
  /// Number of cells in the horizontal direction
  static const int gridWidth = 20;
  
  /// Number of cells in the vertical direction  
  static const int gridHeight = 30;
  
  /// Size of each cell in logical pixels (calculated at runtime)
  static double cellSize = 20.0;
  
  /// Border radius for game elements
  static const double borderRadius = 4.0;
}

/// Timing constants for gameplay
class TimingConstants {
  /// Total game duration in seconds
  static const int gameDuration = 180; // 3 minutes
  
  /// Base tick rate for snake movement (milliseconds)
  static const int baseTickRate = 150;
  
  /// Fast tick rate when speed boost is active (milliseconds)
  static const int fastTickRate = 100;
  
  /// Multiplayer sync interval (milliseconds)
  static const int syncInterval = 100;
  
  /// Freeze duration from ice fruit (seconds)
  static const int freezeDuration = 3;
  
  /// Speed boost duration (seconds)
  static const int speedBoostDuration = 10;
  
  /// Invincibility duration after respawn (seconds)
  static const int invincibilityDuration = 2;
  
  /// Countdown before game starts
  static const int startCountdown = 3;
}

/// Power-up effect values
class PowerUpValues {
  /// Points gained from normal fruit
  static const int normalFruitPoints = 1;
  
  /// Points gained from super fruit
  static const int superFruitPoints = 3;
  
  /// Points lost by opponent from poison fruit
  static const int poisonFruitPenalty = 2;
  
  /// Minimum snake size (cannot go below this)
  static const int minimumSnakeSize = 3;
  
  /// Speed multiplier when speed boost is active
  static const double speedMultiplier = 1.5;
  
  /// Maximum number of fruits on screen at once
  static const int maxFruitsOnScreen = 5;
  
  /// Chance for special fruit to spawn (0-1)
  static const double specialFruitChance = 0.3;
}

/// Starting positions for players
class SpawnPositions {
  /// Player 1 starting position (top-left area)
  static const int player1StartX = 3;
  static const int player1StartY = 3;
  
  /// Player 2 starting position (top-right area)
  static const int player2StartX = 16;
  static const int player2StartY = 3;
  
  /// Initial snake length
  static const int initialSnakeLength = 3;
}

/// Room code configuration
class RoomConfig {
  /// Length of room code
  static const int roomCodeLength = 6;
  
  /// Characters used in room code
  static const String roomCodeChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  
  /// Room expiry time (minutes)
  static const int roomExpiryMinutes = 30;
}

/// AdMob configuration (replace with actual IDs)
class AdConfig {
  /// Banner ad unit ID (test ID for development)
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  
  /// Interstitial ad unit ID (test ID for development)
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';
  
  /// Rewarded ad unit ID (test ID for development)
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
}

