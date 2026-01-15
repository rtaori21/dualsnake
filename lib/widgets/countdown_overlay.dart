/// Snake Duel - Countdown Overlay Widget
/// 
/// Displays an animated countdown before the game starts.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created animated countdown overlay

import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Countdown overlay displayed before game starts
class CountdownOverlay extends StatefulWidget {
  final int value;

  const CountdownOverlay({
    super.key,
    required this.value,
  });

  @override
  State<CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<CountdownOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  
  int _displayValue = 0;

  @override
  void initState() {
    super.initState();
    _displayValue = widget.value;
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );
    
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0),
      ),
    );
    
    _controller.forward();
  }

  @override
  void didUpdateWidget(CountdownOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.value != oldWidget.value) {
      _displayValue = widget.value;
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GameColors.background.withOpacity(0.8),
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _opacityAnimation.value.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _getCountdownColor(),
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _getCountdownColor().withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _displayValue > 0 
                          ? _displayValue.toString() 
                          : 'GO!',
                      style: TextStyle(
                        fontSize: _displayValue > 0 ? 72 : 48,
                        fontWeight: FontWeight.bold,
                        color: _getCountdownColor(),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getCountdownColor() {
    switch (_displayValue) {
      case 3:
        return GameColors.danger;
      case 2:
        return GameColors.neonOrange;
      case 1:
        return GameColors.neonYellow;
      default:
        return GameColors.neonGreen;
    }
  }
}

