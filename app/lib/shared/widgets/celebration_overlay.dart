import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/animations.dart';

/// Full-screen confetti celebration overlay.
///
/// Shows particle burst on meal log success, achievement unlock, streak milestone.
/// Auto-dismisses after [duration]. Call [CelebrationOverlay.show(context)] to trigger.
class CelebrationOverlay extends StatefulWidget {
  final Duration duration;
  final VoidCallback? onDismiss;

  const CelebrationOverlay({
    super.key,
    this.duration = AppAnimations.celebration,
    this.onDismiss,
  });

  /// Show celebration as an overlay on top of the current screen.
  static void show(BuildContext context, {Duration? duration}) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => CelebrationOverlay(
        duration: duration ?? AppAnimations.celebration,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;
  final _random = math.Random();

  static const _particleCount = 50;
  static const _colors = [
    AppColors.neon500,
    AppColors.electric500,
    AppColors.saffron500,
    AppColors.turmeric500,
    AppColors.leaf500,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..forward();

    _particles = List.generate(_particleCount, (_) => _Particle(
      x: _random.nextDouble(),
      y: -_random.nextDouble() * 0.3,
      vx: (_random.nextDouble() - 0.5) * 2,
      vy: _random.nextDouble() * 3 + 2,
      size: _random.nextDouble() * 6 + 3,
      color: _colors[_random.nextInt(_colors.length)],
      rotation: _random.nextDouble() * math.pi * 2,
      rotationSpeed: (_random.nextDouble() - 0.5) * 4,
      shape: _random.nextInt(3), // 0=circle, 1=diamond, 2=rect
    ));

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          final opacity = t < 0.7 ? 1.0 : (1.0 - (t - 0.7) / 0.3);

          return Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _ConfettiPainter(
                particles: _particles,
                progress: t,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Particle {
  final double x, y, vx, vy, size, rotation, rotationSpeed;
  final Color color;
  final int shape;

  const _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.rotation,
    required this.rotationSpeed,
    required this.shape,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = progress;
      final gravity = 0.5 * t * t;
      final px = (p.x + p.vx * t * 0.15) * size.width;
      final py = (p.y + p.vy * t * 0.3 + gravity) * size.height;
      final angle = p.rotation + p.rotationSpeed * t;

      if (py > size.height || py < -20) continue;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);

      final paint = Paint()..color = p.color;

      switch (p.shape) {
        case 0: // circle
          canvas.drawCircle(Offset.zero, p.size / 2, paint);
        case 1: // diamond
          final path = Path()
            ..moveTo(0, -p.size)
            ..lineTo(p.size * 0.6, 0)
            ..lineTo(0, p.size)
            ..lineTo(-p.size * 0.6, 0)
            ..close();
          canvas.drawPath(path, paint);
        case 2: // rectangle
          canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.4),
            paint,
          );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
