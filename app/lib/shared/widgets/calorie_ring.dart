import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/theme/animations.dart';

/// Premium 3D-feel calorie ring — the hero widget of the home dashboard.
///
/// Features:
/// - Gradient stroke with animated fill
/// - Glowing dot at the tip
/// - Inner shadow for depth
/// - Pulsing glow when over target
/// - Animated number count-up in center
class CalorieRing extends StatefulWidget {
  final int consumed;
  final int target;
  final double size;
  final double strokeWidth;

  const CalorieRing({
    super.key,
    required this.consumed,
    required this.target,
    this.size = 220,
    this.strokeWidth = 14,
  });

  @override
  State<CalorieRing> createState() => _CalorieRingState();
}

class _CalorieRingState extends State<CalorieRing>
    with TickerProviderStateMixin {
  late AnimationController _ringCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _ringAnim;
  late Animation<double> _pulseAnim;

  double get _progress =>
      widget.target > 0 ? widget.consumed / widget.target : 0.0;

  bool get _isOver => widget.consumed > widget.target;

  @override
  void initState() {
    super.initState();

    _ringCtrl = AnimationController(vsync: this, duration: AppAnimations.ring);
    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOutCubic);
    _ringCtrl.forward();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_pulseCtrl);
    if (_isOver) _pulseCtrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(CalorieRing old) {
    super.didUpdateWidget(old);
    if (old.consumed != widget.consumed || old.target != widget.target) {
      _ringCtrl.forward(from: 0);
      if (_isOver && !_pulseCtrl.isAnimating) {
        _pulseCtrl.repeat(reverse: true);
      } else if (!_isOver && _pulseCtrl.isAnimating) {
        _pulseCtrl.stop();
        _pulseCtrl.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.target - widget.consumed;
    final gradient = _isOver ? AppColors.overTargetGradient : AppColors.calorieRingGradient;

    return AnimatedBuilder(
      animation: Listenable.merge([_ringAnim, _pulseAnim]),
      builder: (context, _) {
        final pulseGlow = _isOver ? _pulseAnim.value * 0.3 : 0.0;

        return Container(
          width: widget.size + 20,
          height: widget.size + 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              if (_isOver)
                BoxShadow(
                  color: AppColors.error500.withValues(alpha: 0.15 + pulseGlow),
                  blurRadius: 40,
                  spreadRadius: 5,
                )
              else
                BoxShadow(
                  color: AppColors.neon500.withValues(alpha: 0.08),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ring
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CalorieRingPainter(
                  progress: _progress.clamp(0.0, 1.5) * _ringAnim.value,
                  strokeWidth: widget.strokeWidth,
                  gradient: gradient,
                  isOver: _isOver,
                ),
              ),

              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Consumed calories (big number)
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: widget.consumed),
                    duration: AppAnimations.countUp,
                    curve: Curves.easeOutCubic,
                    builder: (_, val, __) => Text(
                      val.toString(),
                      style: AppTypography.numericHero.copyWith(
                        color: _isOver ? AppColors.error500 : AppColors.textPrimary,
                        shadows: _isOver
                            ? [Shadow(color: AppColors.error500.withValues(alpha: 0.4), blurRadius: 12)]
                            : [Shadow(color: AppColors.neon500.withValues(alpha: 0.2), blurRadius: 8)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'kcal eaten',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Remaining badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isOver
                          ? AppColors.error500.withValues(alpha: 0.15)
                          : AppColors.neon500.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isOver
                            ? AppColors.error500.withValues(alpha: 0.3)
                            : AppColors.neon500.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      _isOver
                          ? '${(-remaining).abs()} over'
                          : '$remaining left',
                      style: AppTypography.labelSm.copyWith(
                        color: _isOver ? AppColors.error500 : AppColors.neon500,
                        fontWeight: FontWeight.w600,
                      ),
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

class _CalorieRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Gradient gradient;
  final bool isOver;

  _CalorieRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradient,
    required this.isOver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track with depth
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surface200
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    // Inner shadow (depth effect)
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surface0.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 4),
    );

    if (progress <= 0) return;

    // Progress arc
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, progressPaint);

    // Glow along the arc
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweepAngle,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 6
        ..strokeCap = StrokeCap.round
        ..shader = gradient.createShader(rect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Bright dot at tip
    final tipAngle = -math.pi / 2 + sweepAngle;
    final tipX = center.dx + radius * math.cos(tipAngle);
    final tipY = center.dy + radius * math.sin(tipAngle);

    // Outer glow
    canvas.drawCircle(
      Offset(tipX, tipY),
      strokeWidth * 0.8,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // Core dot
    canvas.drawCircle(
      Offset(tipX, tipY),
      strokeWidth * 0.35,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_CalorieRingPainter old) =>
      old.progress != progress || old.isOver != isOver;
}
