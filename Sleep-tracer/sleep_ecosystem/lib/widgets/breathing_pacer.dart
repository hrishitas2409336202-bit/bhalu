import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Animated breathing pacer circle — expands on inhale, holds, contracts on exhale.
class BreathingPacer extends StatefulWidget {
  final bool isActive;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;

  const BreathingPacer({
    super.key,
    this.isActive = true,
    this.inhaleSeconds = 4,
    this.holdSeconds = 7,
    this.exhaleSeconds = 8,
  });

  @override
  State<BreathingPacer> createState() => _BreathingPacerState();
}

class _BreathingPacerState extends State<BreathingPacer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _phase = 'Inhale';
  int _phaseIndex = 0;

  @override
  void initState() {
    super.initState();
    final totalDuration = widget.inhaleSeconds + widget.holdSeconds + widget.exhaleSeconds;
    _controller = AnimationController(
      duration: Duration(seconds: totalDuration),
      vsync: this,
    );

    if (widget.isActive) {
      _controller.repeat();
    }

    _controller.addListener(_updatePhase);
  }

  void _updatePhase() {
    final total = widget.inhaleSeconds + widget.holdSeconds + widget.exhaleSeconds;
    final progress = _controller.value;
    final inhaleEnd = widget.inhaleSeconds / total;
    final holdEnd = (widget.inhaleSeconds + widget.holdSeconds) / total;

    String newPhase;
    int newIndex;
    if (progress < inhaleEnd) {
      newPhase = 'Inhale';
      newIndex = 0;
    } else if (progress < holdEnd) {
      newPhase = 'Hold';
      newIndex = 1;
    } else {
      newPhase = 'Exhale';
      newIndex = 2;
    }

    if (newIndex != _phaseIndex) {
      setState(() {
        _phase = newPhase;
        _phaseIndex = newIndex;
      });
    }
  }

  @override
  void didUpdateWidget(BreathingPacer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_updatePhase);
    _controller.dispose();
    super.dispose();
  }

  double _computeScale() {
    final total = widget.inhaleSeconds + widget.holdSeconds + widget.exhaleSeconds;
    final progress = _controller.value;
    final inhaleEnd = widget.inhaleSeconds / total;
    final holdEnd = (widget.inhaleSeconds + widget.holdSeconds) / total;

    if (progress < inhaleEnd) {
      // Inhale: scale from 0.6 to 1.0
      return 0.6 + 0.4 * (progress / inhaleEnd);
    } else if (progress < holdEnd) {
      // Hold: stay at 1.0
      return 1.0;
    } else {
      // Exhale: scale from 1.0 to 0.6
      final exhaleProgress = (progress - holdEnd) / (1.0 - holdEnd);
      return 1.0 - 0.4 * exhaleProgress;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final scale = _computeScale();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glow
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.brightCyan.withOpacity(0.2 * scale),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Main circle
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppTheme.brightCyan.withOpacity(0.3),
                            AppTheme.royalBlue.withOpacity(0.1),
                          ],
                        ),
                        border: Border.all(
                          color: AppTheme.brightCyan.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  // Inner circle
                  Transform.scale(
                    scale: scale * 0.6,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.brightCyan.withOpacity(0.15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _phase,
                key: ValueKey(_phase),
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.brightCyan,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.inhaleSeconds}s — ${widget.holdSeconds}s — ${widget.exhaleSeconds}s',
              style: AppTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}
