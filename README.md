# Snake Duel

A competitive, fast-paced 2D multiplayer snake game built with Flutter and the Flame game engine.

## Overview

**Snake Duel** is a modern take on the classic snake game. Players compete over 3-minute sessions to grow the longest snake. The game features strategic power-ups, cross-platform compatibility (Android first), and an AI mode for solo play.

## Features

- **Single Player (vs AI)**: Play against a computer-controlled snake
- **Multiplayer**: Create or join rooms with 6-digit codes to play with friends
- **5 Types of Power-ups**:
  - 🔴 **Normal Fruit**: +1 size
  - ⭐ **Super Fruit**: +3 size  
  - ☠️ **Poison Fruit**: Reduces opponent's size by 2
  - 🧊 **Ice Fruit**: Freezes opponent for 3 seconds
  - ⚡ **Speed Fruit**: 1.5x speed for 10 seconds
- **Wall Wrap-around**: Snakes wrap to the other side instead of dying
- **Self-Collision Respawn**: Hit yourself? Respawn at start (keep your size!)
- **Invincibility**: 2-second blinking invincibility after respawn
- **Beautiful Neon UI**: Cyberpunk-inspired aesthetic with smooth animations

## Tech Stack

- **Framework**: Flutter 3.x
- **Game Engine**: Flame Engine 1.15+
- **Backend**: Firebase (Auth, Realtime Database, Firestore)
- **State Management**: Provider
- **Ads**: Google AdMob (planned)

## Prerequisites

- Flutter SDK 3.2.0 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / Xcode (for mobile development)
- Firebase project (for multiplayer features)

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/snake-duel.git
cd snake-duel
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase (Optional - for Multiplayer)

1. Create a new Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add Android/iOS apps to your Firebase project
3. Download configuration files:
   - `google-services.json` for Android → place in `android/app/`
   - `GoogleService-Info.plist` for iOS → place in `ios/Runner/`
4. Run FlutterFire CLI to generate configuration:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

### 4. Add Font Assets

Download the Orbitron font family from [Google Fonts](https://fonts.google.com/specimen/Orbitron) and place:
- `Orbitron-Regular.ttf`
- `Orbitron-Bold.ttf`

in the `assets/fonts/` directory.

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── config/
│   ├── constants.dart    # Game configuration values
│   └── theme.dart        # Visual theme and colors
├── game/
│   ├── components/       # Flame components (snake, fruit, grid)
│   └── snake_duel_game.dart  # Main Flame game class
├── models/
│   ├── direction.dart    # Movement direction enum
│   ├── fruit.dart        # Fruit/power-up model
│   ├── game_state.dart   # Complete game state
│   ├── player.dart       # Player profile model
│   ├── position.dart     # Grid position model
│   ├── room.dart         # Multiplayer room model
│   └── snake.dart        # Snake model with effects
├── providers/
│   ├── auth_provider.dart   # Authentication state
│   ├── game_provider.dart   # Game logic and AI
│   └── room_provider.dart   # Multiplayer room management
├── screens/
│   ├── game_over_screen.dart
│   ├── game_screen.dart
│   ├── home_screen.dart
│   ├── lobby_screen.dart
│   ├── profile_screen.dart
│   └── splash_screen.dart
├── widgets/
│   ├── animated_background.dart
│   ├── countdown_overlay.dart
│   ├── game_hud.dart
│   ├── neon_button.dart
│   └── pause_menu.dart
└── main.dart
```

## Gameplay

### Controls
- **Swipe**: Change snake direction (4-way: up, down, left, right)

### Rules
- Game duration: 3 minutes
- Cannot reverse direction (180° turn)
- Walls wrap around to opposite side
- Self-collision respawns you at starting position
- Hitting the opponent's body respawns you
- Highest length at 0:00 wins!

### Power-up Strategy
- **Normal fruits** (70% spawn rate): Safe, consistent growth
- **Special fruits** (30% spawn rate): Risk vs reward
  - Poison and Ice affect your opponent
  - Speed can help you grab fruits faster (but harder to control!)

## Development

### Running Tests

```bash
flutter test
```

### Building for Release

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## Roadmap

### Phase 1: MVP (Current)
- [x] Core gameplay mechanics
- [x] Single-player vs AI
- [x] Multiplayer room system (UI ready)
- [x] All power-ups
- [x] Profile and stats tracking

### Phase 2: Polishing
- [ ] Sound effects and music
- [ ] Settings screen
- [ ] Google AdMob integration
- [ ] Firebase multiplayer sync

### Phase 3: Launch
- [ ] iOS build and testing
- [ ] App Store / Play Store submission
- [ ] Random matchmaking

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with [Flutter](https://flutter.dev) and [Flame Engine](https://flame-engine.org)
- Inspired by classic snake games and modern competitive mobile games
- Neon/cyberpunk aesthetic inspired by indie game UI designs

