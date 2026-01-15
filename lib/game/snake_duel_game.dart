/// Snake Duel - Flame Game Engine
/// 
/// The main Flame game class that handles rendering and game loop.
/// Manages snake and fruit components, input handling, and visual effects.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created main game class with Flame engine
///   - Implemented grid rendering and snake/fruit components

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../config/theme.dart';
import '../models/direction.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import 'components/snake_component.dart';
import 'components/fruit_component.dart';
import 'components/grid_component.dart';

/// The main Flame game for Snake Duel
class SnakeDuelGame extends FlameGame with PanDetector, TapDetector {
  final GameProvider gameProvider;
  
  /// Cell size calculated based on screen size
  late double cellSize;
  
  /// Grid offset for centering
  late Offset gridOffset;
  
  /// Snake components
  SnakeComponent? _snake1Component;
  SnakeComponent? _snake2Component;
  
  /// Grid component
  GridComponent? _gridComponent;
  
  /// Fruit components
  final List<FruitComponent> _fruitComponents = [];
  
  /// Track swipe for direction input
  Offset _swipeStart = Offset.zero;
  bool _isSwiping = false;

  SnakeDuelGame({required this.gameProvider});

  @override
  Color backgroundColor() => GameColors.gridBackground;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Calculate cell size based on screen
    _calculateGridSize();
    
    // Add grid background
    _gridComponent = GridComponent(
      gridWidth: GridConstants.gridWidth,
      gridHeight: GridConstants.gridHeight,
      cellSize: cellSize,
      offset: gridOffset,
    );
    add(_gridComponent!);
    
    // Initialize snake components
    _initializeSnakes();
  }

  /// Calculates the cell size to fit the screen
  void _calculateGridSize() {
    final screenWidth = size.x;
    final screenHeight = size.y;
    
    // Leave some padding
    final availableWidth = screenWidth - 20;
    final availableHeight = screenHeight - 20;
    
    // Calculate cell size based on grid dimensions
    final cellWidth = availableWidth / GridConstants.gridWidth;
    final cellHeight = availableHeight / GridConstants.gridHeight;
    
    // Use the smaller dimension to ensure grid fits
    cellSize = cellWidth < cellHeight ? cellWidth : cellHeight;
    
    // Update the global constant
    GridConstants.cellSize = cellSize;
    
    // Calculate offset to center the grid
    final gridPixelWidth = cellSize * GridConstants.gridWidth;
    final gridPixelHeight = cellSize * GridConstants.gridHeight;
    
    gridOffset = Offset(
      (screenWidth - gridPixelWidth) / 2,
      (screenHeight - gridPixelHeight) / 2,
    );
  }

  /// Initializes snake components
  void _initializeSnakes() {
    final gameState = gameProvider.gameState;
    if (gameState == null) return;
    
    // Remove existing snake components
    _snake1Component?.removeFromParent();
    _snake2Component?.removeFromParent();
    
    // Create new snake components
    _snake1Component = SnakeComponent(
      snake: gameState.snake1,
      cellSize: cellSize,
      offset: gridOffset,
    );
    
    _snake2Component = SnakeComponent(
      snake: gameState.snake2,
      cellSize: cellSize,
      offset: gridOffset,
    );
    
    add(_snake1Component!);
    add(_snake2Component!);
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    final gameState = gameProvider.gameState;
    if (gameState == null || gameState.status != GameStatus.playing) return;
    
    // Update snake components with latest state
    _snake1Component?.updateSnake(gameState.snake1);
    _snake2Component?.updateSnake(gameState.snake2);
    
    // Update fruit components
    _updateFruits(gameState);
  }

  /// Updates fruit components to match game state
  void _updateFruits(GameState gameState) {
    // Remove fruits that no longer exist
    _fruitComponents.removeWhere((component) {
      final exists = gameState.fruits.any((f) => f.id == component.fruit.id);
      if (!exists) {
        component.removeFromParent();
      }
      return !exists;
    });
    
    // Add new fruits
    for (final fruit in gameState.fruits) {
      final exists = _fruitComponents.any((c) => c.fruit.id == fruit.id);
      if (!exists) {
        final component = FruitComponent(
          fruit: fruit,
          cellSize: cellSize,
          offset: gridOffset,
        );
        _fruitComponents.add(component);
        add(component);
      }
    }
  }

  @override
  void onPanStart(DragStartInfo info) {
    _swipeStart = info.eventPosition.global;
    _isSwiping = true;
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (!_isSwiping) return;
    
    final current = info.eventPosition.global;
    final delta = current - _swipeStart;
    
    // Require minimum swipe distance
    if (delta.distance > 30) {
      final direction = Direction.fromDelta(delta.dx, delta.dy);
      gameProvider.changeDirection(direction);
      _isSwiping = false;
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    _isSwiping = false;
  }

  /// Called when the game screen size changes
  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _calculateGridSize();
    
    // Update grid component
    _gridComponent?.updateSize(cellSize, gridOffset);
    
    // Update snake components
    _snake1Component?.updateSize(cellSize, gridOffset);
    _snake2Component?.updateSize(cellSize, gridOffset);
    
    // Update fruit components
    for (final component in _fruitComponents) {
      component.updateSize(cellSize, gridOffset);
    }
  }

  /// Resets the game for a rematch
  void reset() {
    // Clear fruits
    for (final component in _fruitComponents) {
      component.removeFromParent();
    }
    _fruitComponents.clear();
    
    // Reinitialize snakes
    _initializeSnakes();
  }
}

