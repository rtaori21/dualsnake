/// Snake Duel - Neon Button Widget
/// 
/// A customizable button with neon glow effects and animations
/// for the game's cyberpunk/arcade aesthetic.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created neon button with glow effects

import 'package:flutter/material.dart';
import '../config/theme.dart';

/// A button with neon glow effect
class NeonButton extends StatefulWidget {
  final String text;
  final IconData? icon;
  final Color color;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double width;

  const NeonButton({
    super.key,
    required this.text,
    this.icon,
    required this.color,
    this.onPressed,
    this.isLoading = false,
    this.width = double.infinity,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;
    final effectiveColor = isDisabled 
        ? widget.color.withOpacity(0.3) 
        : widget.color;
    
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTapDown: isDisabled ? null : (_) {
            setState(() => _isPressed = true);
          },
          onTapUp: isDisabled ? null : (_) {
            setState(() => _isPressed = false);
          },
          onTapCancel: () {
            setState(() => _isPressed = false);
          },
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: widget.width,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: _isPressed 
                  ? effectiveColor.withOpacity(0.2) 
                  : GameColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: effectiveColor,
                width: 2,
              ),
              boxShadow: isDisabled
                  ? null
                  : [
                      BoxShadow(
                        color: effectiveColor.withOpacity(
                          _isPressed ? 0.6 : _glowAnimation.value,
                        ),
                        blurRadius: _isPressed ? 20 : 15,
                        spreadRadius: _isPressed ? 2 : 1,
                      ),
                    ],
            ),
            child: widget.isLoading
                ? Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: effectiveColor,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: effectiveColor,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Text(
                        widget.text,
                        style: TextStyle(
                          color: effectiveColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

