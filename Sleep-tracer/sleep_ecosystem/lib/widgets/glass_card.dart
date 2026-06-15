import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart'; // also imports ThemeColors extension

/// Premium glassmorphism card with real BackdropFilter blur,
/// animated tap ripple, shimmer border glow, and depth shadows.
class GlassCard extends StatefulWidget {
  final Widget child;
  final Color? glowColor;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? borderLeftColor;
  final double blurStrength;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.glowColor,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderLeftColor,
    this.blurStrength = 12.0,
    this.borderRadius = AppTheme.radiusMd,
  });

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 220),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.975).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeIn),
    );
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glowColor = widget.glowColor ?? AppTheme.royalBlue;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: widget.onTap != null
          ? (_) => _pressController.forward()
          : null,
      onTapUp: widget.onTap != null
          ? (_) => _pressController.reverse()
          : null,
      onTapCancel: widget.onTap != null
          ? () => _pressController.reverse()
          : null,
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: widget.blurStrength,
                  sigmaY: widget.blurStrength,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.cardOverlay,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: Color.lerp(
                        context.border,
                        glowColor.withOpacity(0.5),
                        _glowAnim.value,
                      )!,
                      width: 1.0 + _glowAnim.value * 0.5,
                    ),
                    boxShadow: [
                      ...AppTheme.cardShadow,
                      BoxShadow(
                        color: glowColor.withOpacity(
                            0.06 + _glowAnim.value * 0.1),
                        blurRadius: 24,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: widget.borderLeftColor != null
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 4,
                                decoration: BoxDecoration(
                                  color: widget.borderLeftColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(widget.borderRadius),
                                    bottomLeft: Radius.circular(widget.borderRadius),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: widget.padding,
                                  child: widget.child,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: widget.padding,
                          child: widget.child,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
