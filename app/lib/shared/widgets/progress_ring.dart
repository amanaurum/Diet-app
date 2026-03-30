import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/theme/animations.dart';

/// Mini gradient progress ring for macros (protein, carbs, fat, fiber).
///
/// Animated on load with configurable gradient, size, and stroke width.
/// Shows value and label in center when [showLabel] is true.
class ProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0+
  final double size;
  final double strokeWidth;
  final Gradient gradient;
  final Color trackColor;
  final String? label;
  final String? value;
  final TextStyle? valueStyle;
  final TextStyle? labelStyle;
  final Duration duration;
  final bool showLabel;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 56,
    this.strokeWidth = 5,
    this.gradient = AppColors.neonGradient,
    this.trackColor = const Color(0xFF1A1A24),
    this.label,
    this.value,
    this.valueStyle,
    this.labelStyle,
    this.duration = AppAnimations.ring,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: progress.clamp(0.0, 1.5)),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, child) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: animatedProgress,
                  strokeWidth: strokeWidth,
                  gradient: gradient,
                  trackColor: trackColor,
                ),
              ),
              if (showLabel && (value != null || label != null))
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (value != null)
                      Text(
                        value!,
                        style: valueStyle ?? AppTypography.numericSm.copyWith(
                          fontSize: size * 0.22,
                        ),
                      ),
                    if (label != null)
                      Text(
                        label!,
                        style: labelStyle ?? AppTypography.labelSm.copyWith(
                          fontSize: size * 0.13,
                          color: AppColors.textTertiary,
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

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Gradient gradient;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradient,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      final progressPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = gradient.createShader(rect);

      canvas.drawArc(
        rect,
        -math.pi / 2, // start from top
        sweepAngle,
        false,
        progressPaint,
      );

      // Glow dot at tip
      final tipAngle = -math.pi / 2 + sweepAngle;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(tipX, tipY), strokeWidth * 0.4, glowPaint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.strokeWidth != strokeWidth;
}
