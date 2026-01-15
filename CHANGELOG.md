# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- Sound effects and background music
- Settings screen with audio controls
- Google AdMob integration
- Firebase real-time multiplayer sync
- iOS App Store deployment

## [1.0.0] - 2025-12-27

### Added
- Initial release with core gameplay features

#### Gameplay
- Snake movement with 4-way directional controls (swipe)
- Wall wrap-around mechanics (snake teleports to opposite side)
- Self-collision detection with position respawn (size preserved)
- Opponent collision detection
- 3-minute timed matches
- Victory determination based on snake length

#### Power-ups
- Normal Fruit: +1 size (red circle)
- Super Fruit: +3 size (gold star)
- Poison Fruit: Reduces opponent size by 2 (purple X)
- Ice Fruit: Freezes opponent for 3 seconds (blue cube)
- Speed Fruit: 1.5x speed boost for 10 seconds (lightning bolt)

#### Single Player
- AI opponent with pathfinding (moves toward nearest fruit)
- AI collision avoidance logic
- Adjustable difficulty through code constants

#### Multiplayer
- Room creation with 6-digit codes
- Room joining with code entry
- Lobby screen with player status
- Host/Guest role management
- Firebase integration structure (pending full sync)

#### User Management
- Guest login with auto-generated names
- Profile screen with stats display
- Display name editing
- Google Sign-In integration (structure ready)
- Stats tracking: games played, wins, high score, win rate

#### UI/UX
- Neon/cyberpunk themed dark interface
- Animated splash screen with logo
- Particle effect animated backgrounds
- Glowing neon buttons with press feedback
- Game HUD with scores and countdown timer
- Red flashing timer when under 30 seconds
- Animated countdown before game start (3, 2, 1, GO!)
- Pause menu with quit confirmation
- Game over screen with win/lose/tie states
- Score cards with winner highlight

#### Technical
- Flutter framework with Flame game engine
- Provider state management
- Firebase dependencies configured
- AdMob dependencies included
- Modular code architecture

### Changed
- N/A (initial release)

### Fixed
- N/A (initial release)

### Removed
- N/A (initial release)

---

## Version History Summary

| Version | Date | Description |
|---------|------|-------------|
| 1.0.0 | 2025-12-27 | Initial MVP release |

