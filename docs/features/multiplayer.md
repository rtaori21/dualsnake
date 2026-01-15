# Multiplayer Feature

## Overview
The multiplayer feature allows two players to compete in real-time using a room code system. One player hosts a room and shares the code, while the other joins.

## Features

### Room System

#### Creating a Room
1. Host taps "CREATE ROOM" on home screen
2. System generates a 6-digit alphanumeric code
3. Host waits in lobby for player 2 to join
4. Room displays on Lobby screen with code and player status

#### Joining a Room
1. Guest taps "JOIN ROOM" on home screen
2. Dialog prompts for 6-digit room code
3. System validates code and connects to room
4. Guest sees lobby screen with both players

### Room Codes
- Format: 6 uppercase alphanumeric characters (e.g., "ABC123")
- Generated using characters: A-Z, 0-9
- Unique per session
- Expires after 30 minutes if unused

### Player Roles

| Role | Player | Position | Features |
|------|--------|----------|----------|
| Host | Player 1 | Top-left spawn | Controls game start, acts as "server" |
| Guest | Player 2 | Top-right spawn | Waits for host to start |

## Implementation

### Room Model
```dart
class Room {
  final String code;
  final String hostId;
  String hostName;
  String? guestId;
  String? guestName;
  bool gameStarted;
  Map<String, dynamic>? gameState;
}
```

### Firebase Structure (Planned)
```
rooms/
├── ABC123/
│   ├── code: "ABC123"
│   ├── hostId: "user_123"
│   ├── hostName: "Player1"
│   ├── guestId: "user_456"
│   ├── guestName: "Player2"
│   ├── gameStarted: true
│   └── gameState/
│       ├── snake1: {...}
│       ├── snake2: {...}
│       ├── fruits: [...]
│       └── remainingTime: 150
```

### Synchronization Strategy (Planned)

#### Host as Authority
- Host device calculates fruit spawning
- Host validates collisions
- Host broadcasts game state

#### Update Frequency
- Game state sync: Every 100ms
- Direction input: Immediate on change
- Collision events: Immediate

#### Conflict Resolution
- Host's game state is authoritative
- Guest receives state updates
- Latency compensation for smooth movement

## Files Changed

| File | Changes |
|------|---------|
| `lib/models/room.dart` | Room model with code generation |
| `lib/providers/room_provider.dart` | Room CRUD operations |
| `lib/screens/lobby_screen.dart` | Lobby UI with player status |
| `lib/screens/home_screen.dart` | Create/Join room buttons |

## Current Status

### Implemented
- Room code generation
- Lobby UI with waiting state
- Player role management (host/guest)
- Room joining dialog
- Player status display

### Pending (Firebase Integration)
- Real-time room sync
- Game state synchronization
- Direction input transmission
- Disconnect handling
- Room cleanup on timeout

## How to Use

### Host a Game
```dart
// In RoomProvider
final roomCode = await roomProvider.createRoom();
// Navigate to lobby with roomCode and isHost: true
```

### Join a Game
```dart
// In RoomProvider
final success = await roomProvider.joinRoom(roomCode);
// Navigate to lobby with roomCode and isHost: false
```

### Start Game (Host Only)
```dart
// In RoomProvider
await roomProvider.startGame();
// Both players navigate to game screen
```

## UI Flow

```
Home Screen
    │
    ├── [CREATE ROOM] → Generate Code → Lobby (Host)
    │                                       │
    │                                   [Wait for P2]
    │                                       │
    │                                   [START GAME]
    │                                       │
    └── [JOIN ROOM] → Enter Code → Lobby (Guest)
                                       │
                                   [Wait for Host]
                                       │
                                   Game Screen ←──┘
```

## Configuration

Located in `lib/config/constants.dart`:
```dart
class RoomConfig {
  static const int roomCodeLength = 6;
  static const String roomCodeChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  static const int roomExpiryMinutes = 30;
}

class TimingConstants {
  static const int syncInterval = 100; // ms
}
```

## Testing Scenarios

1. **Create Room**: Code is generated and displayed
2. **Join Room**: Valid code connects to host
3. **Invalid Code**: Error message shown
4. **Full Room**: Error "Room is full"
5. **Start Game**: Both players transition to game
6. **Leave Room**: Proper cleanup occurs

