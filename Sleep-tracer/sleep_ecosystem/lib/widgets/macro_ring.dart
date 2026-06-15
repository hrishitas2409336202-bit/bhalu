import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Interlocking macro nutrient rings (protein, carbs, fat).
class MacroRing extends StatefulWidget {
  final double proteinProgress;
  final double carbsProgress;
  final double fatProgress;
  final double totalCalories;
  final double targetCalories;
  final double size;
  final bool showText;

  const MacroRing({
    super.key,
    required this.proteinProgress,
    required this.carbsProgress,
    required this.fatProgress,
    required this.totalCalories,
    required this.targetCalories,
    this.size = 200,
    this.showText = true,
  });

  @override
  State<MacroRing> createState() => _MacroRingState();
}

class _MacroRingState extends State<MacroRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _MacroRingPainter(
                  proteinProgress: widget.proteinProgress * _animation.value,
                  carbsProgress: widget.carbsProgress * _animation.value,
                  fatProgress: widget.fatProgress * _animation.value,
                ),
              ),
              if (widget.showText)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.totalCalories.round()}',
                      style: AppTheme.metricValue,
                    ),
                    Text(
                      '/ ${widget.targetCalories.round()} cal',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MacroRingPainter extends CustomPainter {
  final double proteinProgress;
  final double carbsProgress;
  final double fatProgress;

  _MacroRingPainter({
    required this.proteinProgress,
    required this.carbsProgress,
    required this.fatProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 10.0;
    const gap = 14.0;

    final rings = [
      _RingData(radius: (size.width - strokeWidth) / 2, progress: proteinProgress, color: AppTheme.royalBlue),
      _RingData(radius: (size.width - strokeWidth) / 2 - gap, progress: carbsProgress, color: AppTheme.brightCyan),
      _RingData(radius: (size.width - strokeWidth) / 2 - gap * 2, progress: fatProgress, color: AppTheme.amber),
    ];

    for (final ring in rings) {
      // Background
      final bgPaint = Paint()
        ..color = ring.color.withOpacity(0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawCircle(center, ring.radius, bgPaint);

      // Foreground
      final fgPaint = Paint()
        ..color = ring.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final rect = Rect.fromCircle(center: center, radius: ring.radius);
      canvas.drawArc(rect, -pi / 2, 2 * pi * ring.progress, false, fgPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MacroRingPainter oldDelegate) =>
      oldDelegate.proteinProgress != proteinProgress ||
      oldDelegate.carbsProgress != carbsProgress ||
      oldDelegate.fatProgress != fatProgress;
}

class _RingData {
  final double radius;
  final double progress;
  final Color color;

  const _RingData({required this.radius, required this.progress, required this.color});
}
