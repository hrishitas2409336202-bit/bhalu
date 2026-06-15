import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Advanced multi-ring sleep score widget with:
/// - Animated count-up score number
/// - Three concentric rings: Sleep, Recovery, Readiness
/// - Glowing dot tip on each arc
/// - Inner sparkle particles
class SleepScoreRing extends StatefulWidget {
  final int score;
  final double size;
  final double strokeWidth;
  final int recoveryScore;
  final int readinessScore;

  const SleepScoreRing({
    super.key,
    required this.score,
    this.size = 200,
    this.strokeWidth = 13,
    this.recoveryScore = 76,
    this.readinessScore = 82,
  });

  @override
  State<SleepScoreRing> createState() => _SleepScoreRingState();
}

class _SleepScoreRingState extends State<SleepScoreRing>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _pulseController;
  late AnimationController _countController;
  late Animation<double> _ringAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<int> _countAnimation;

  @override
  void initState() {
    super.initState();

    _ringController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2200),
      vsync: this,
    )..repeat(reverse: true);
    _countController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    );

    _ringAnimation = CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeOutCubic,
    );
    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _countAnimation = IntTween(begin: 0, end: widget.score).animate(
      CurvedAnimation(parent: _countController, curve: Curves.easeOutCubic),
    );

    _ringController.forward();
    _countController.forward();
  }

  @override
  void didUpdateWidget(SleepScoreRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _countAnimation = IntTween(
        begin: _countAnimation.value,
        end: widget.score,
      ).animate(CurvedAnimation(
        parent: _countController,
        curve: Curves.easeOutCubic,
      ));
      _ringController
        ..reset()
        ..forward();
      _countController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _pulseController.dispose();
    _countController.dispose();
    super.dispose();
  }

  Color get _gradeColor {
    final s = widget.score;
    if (s >= 90) return AppTheme.success;
    if (s >= 75) return AppTheme.brightCyan;
    if (s >= 60) return AppTheme.warning;
    return AppTheme.danger;
  }

  String get _gradeLabel {
    final s = widget.score;
    if (s >= 90) return 'Excellent';
    if (s >= 75) return 'Good';
    if (s >= 60) return 'Fair';
    return 'Poor';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_ringAnimation, _pulseAnimation, _countAnimation]),
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ambient glow
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.royalBlue
                          .withOpacity(0.08 * _pulseAnimation.value),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),
              // Three concentric rings
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _MultiRingPainter(
                  sleepProgress: _ringAnimation.value * widget.score / 100.0,
                  recoveryProgress:
                      _ringAnimation.value * widget.recoveryScore / 100.0,
                  readinessProgress:
                      _ringAnimation.value * widget.readinessScore / 100.0,
                  strokeWidth: widget.strokeWidth,
                ),
              ),
              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Score counter
                  Text(
                    '${_countAnimation.value}',
                    style: AppTheme.scoreText.copyWith(
                      fontSize: 44,
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: [AppTheme.royalBlue, AppTheme.brightCyan],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(
                          const Rect.fromLTWH(0, 0, 100, 60),
                        ),
                    ),
                  ),
                  Text(
                    'Sleep Score',
                    style: AppTheme.bodySmall.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  // Grade badge
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: _gradeColor.withOpacity(0.15),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusFull),
                      border: Border.all(
                          color: _gradeColor.withOpacity(0.4), width: 1),
                    ),
                    child: Text(
                      _gradeLabel,
                      style: AppTheme.labelBold
                          .copyWith(color: _gradeColor, fontSize: 10),
                    ),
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

class _MultiRingPainter extends CustomPainter {
  final double sleepProgress;
  final double recoveryProgress;
  final double readinessProgress;
  final double strokeWidth;

  _MultiRingPainter({
    required this.sleepProgress,
    required this.recoveryProgress,
    required this.readinessProgress,
    required this.strokeWidth,
  });

  void _drawRing(
    Canvas canvas,
    Size size,
    double radius,
    double progress,
    List<Color> gradientColors,
    Color bgColor,
    double sw,
  ) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = bgColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0) return;

    final sweepAngle = 2 * pi * progress;

    // Gradient arc
    canvas.drawArc(
      rect,
      -pi / 2,
      sweepAngle,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: -pi / 2,
          endAngle: 3 * pi / 2,
          colors: [...gradientColors, gradientColors.first],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round,
    );

    // Glowing tip dot
    final endAngle = -pi / 2 + sweepAngle;
    final dotX = center.dx + radius * cos(endAngle);
    final dotY = center.dy + radius * sin(endAngle);

    canvas.drawCircle(
      Offset(dotX, dotY),
      sw / 2 + 1,
      Paint()
        ..color = gradientColors.last.withOpacity(0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(dotX, dotY),
      sw / 2 - 1,
      Paint()..color = Colors.white.withOpacity(0.9),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gap = strokeWidth + 5;
    final outerRadius = (size.width - strokeWidth) / 2;
    final midRadius = outerRadius - gap;
    final innerRadius = midRadius - gap;

    // Sleep ring (outer) — blue→cyan
    _drawRing(canvas, size, outerRadius, sleepProgress,
        [AppTheme.royalBlue, AppTheme.brightCyan],
        AppTheme.cardDark.withOpacity(0.5), strokeWidth);

    // Recovery ring (mid) — purple→pink
    _drawRing(canvas, size, midRadius, recoveryProgress,
        [AppTheme.purple, AppTheme.pink],
        AppTheme.cardDark.withOpacity(0.5), strokeWidth - 1.5);

    // Readiness ring (inner) — green→cyan
    _drawRing(canvas, size, innerRadius, readinessProgress,
        [AppTheme.success, AppTheme.brightCyan],
        AppTheme.cardDark.withOpacity(0.5), strokeWidth - 3);
  }

  @override
  bool shouldRepaint(covariant _MultiRingPainter old) =>
      old.sleepProgress != sleepProgress ||
      old.recoveryProgress != recoveryProgress ||
      old.readinessProgress != readinessProgress;
}
