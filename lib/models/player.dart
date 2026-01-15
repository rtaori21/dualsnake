/// Snake Duel - Player Model
/// 
/// Represents a player with their profile data, stats,
/// and authentication information.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created Player class with profile and stats

/// Represents a player's profile and statistics
class Player {
  /// Unique player ID (from Firebase Auth)
  final String id;
  
  /// Display name
  String displayName;
  
  /// Email (if signed in with social)
  String? email;
  
  /// Profile photo URL
  String? photoUrl;
  
  /// Whether this is a guest account
  final bool isGuest;
  
  /// Total number of games played
  int gamesPlayed;
  
  /// Total number of wins
  int wins;
  
  /// Highest score achieved
  int highScore;
  
  /// Total fruits collected
  int totalFruitsCollected;
  
  /// Account creation date
  final DateTime createdAt;
  
  /// Last login date
  DateTime lastLoginAt;

  Player({
    required this.id,
    required this.displayName,
    this.email,
    this.photoUrl,
    this.isGuest = false,
    this.gamesPlayed = 0,
    this.wins = 0,
    this.highScore = 0,
    this.totalFruitsCollected = 0,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       lastLoginAt = lastLoginAt ?? DateTime.now();

  /// Creates a guest player
  factory Player.guest(String id) {
    return Player(
      id: id,
      displayName: 'Guest${id.substring(0, 4).toUpperCase()}',
      isGuest: true,
    );
  }

  /// Creates a player from a map (for Firebase serialization)
  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'] as String,
      displayName: map['displayName'] as String,
      email: map['email'] as String?,
      photoUrl: map['photoUrl'] as String?,
      isGuest: map['isGuest'] as bool? ?? false,
      gamesPlayed: map['gamesPlayed'] as int? ?? 0,
      wins: map['wins'] as int? ?? 0,
      highScore: map['highScore'] as int? ?? 0,
      totalFruitsCollected: map['totalFruitsCollected'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
      lastLoginAt: DateTime.fromMillisecondsSinceEpoch(
        map['lastLoginAt'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  /// Converts player to a map (for Firebase serialization)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'isGuest': isGuest,
      'gamesPlayed': gamesPlayed,
      'wins': wins,
      'highScore': highScore,
      'totalFruitsCollected': totalFruitsCollected,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastLoginAt': lastLoginAt.millisecondsSinceEpoch,
    };
  }

  /// Win rate as a percentage
  double get winRate {
    if (gamesPlayed == 0) return 0.0;
    return (wins / gamesPlayed) * 100;
  }

  /// Updates stats after a game
  void updateStats({
    required int score,
    required bool won,
    required int fruitsCollected,
  }) {
    gamesPlayed++;
    if (won) wins++;
    if (score > highScore) highScore = score;
    totalFruitsCollected += fruitsCollected;
    lastLoginAt = DateTime.now();
  }

  @override
  String toString() => 'Player($displayName, wins: $wins, high: $highScore)';
}

