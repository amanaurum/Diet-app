import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/animations.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/glow_button.dart';

/// Camera-based meal logging screen with dark scanning overlay.
///
/// Features animated scan grid, sweep line, and pulsing frame.
class MealLogScreen extends StatefulWidget {
  const MealLogScreen({super.key});

  @override
  State<MealLogScreen> createState() => _MealLogScreenState();
}

class _MealLogScreenState extends State<MealLogScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanCtrl;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Scan your food',
          style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go(AppRoutes.foodSearch, extra: 'lunch'),
            child: Text(
              'Search instead',
              style: AppTypography.labelMd.copyWith(color: AppColors.neon500),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Camera preview placeholder
                Container(
                  color: AppColors.surface0,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt_outlined,
                          size: 60, color: AppColors.textTertiary),
                        const SizedBox(height: 16),
                        Text(
                          'Camera preview\n(Initialize camera plugin)',
                          style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                // Scan frame with animated corners
                Center(
                  child: SizedBox(
                    width: 260,
                    height: 260,
                    child: AnimatedBuilder(
                      animation: _scanCtrl,
                      builder: (context, _) => CustomPaint(
                        painter: _ScanFramePainter(
                          progress: _scanCtrl.value,
                          isAnalyzing: _isAnalyzing,
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: AppAnimations.fast,
                            child: _isAnalyzing
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 32,
                                        height: 32,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          color: AppColors.neon500,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Analyzing...',
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.neon500,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    'Place food in frame',
                                    key: const ValueKey('hint'),
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Animated sweep line
                if (!_isAnalyzing)
                  Center(
                    child: SizedBox(
                      width: 260,
                      height: 260,
                      child: AnimatedBuilder(
                        animation: _scanCtrl,
                        builder: (context, _) {
                          final y = _scanCtrl.value * 260;
                          return Stack(
                            children: [
                              Positioned(
                                top: y,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 2,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        AppColors.neon500.withValues(alpha: 0.6),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Capture button
          Container(
            color: AppColors.surface0,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
            child: GlowButton(
              label: 'Scan & Analyze',
              icon: Icons.camera_alt_rounded,
              isLoading: _isAnalyzing,
              onTap: () {
                setState(() => _isAnalyzing = true);
                // Simulate analysis delay, then navigate
                Future.delayed(const Duration(seconds: 2), () {
                  if (!mounted) return;
                  setState(() => _isAnalyzing = false);
                  context.go(AppRoutes.scanResult, extra: <String, dynamic>{
                    'food_name': 'Dal Tadka',
                    'calories': 180,
                    'protein_g': 8.5,
                    'carbs_g': 28.0,
                    'fat_g': 4.2,
                    'fiber_g': 6.0,
                  });
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for the scanning frame with L-bracket corners.
class _ScanFramePainter extends CustomPainter {
  final double progress;
  final bool isAnalyzing;

  _ScanFramePainter({required this.progress, required this.isAnalyzing});

  @override
  void paint(Canvas canvas, Size size) {
    final color = isAnalyzing ? AppColors.neon500 : AppColors.neon500.withValues(alpha: 0.6);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const cornerLen = 40.0;
    const r = 12.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, cornerLen)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(cornerLen, 0),
      paint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLen, 0)
        ..lineTo(size.width - r, 0)
        ..quadraticBezierTo(size.width, 0, size.width, r)
        ..lineTo(size.width, cornerLen),
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width, size.height - cornerLen)
        ..lineTo(size.width, size.height - r)
        ..quadraticBezierTo(size.width, size.height, size.width - r, size.height)
        ..lineTo(size.width - cornerLen, size.height),
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(cornerLen, size.height)
        ..lineTo(r, size.height)
        ..quadraticBezierTo(0, size.height, 0, size.height - r)
        ..lineTo(0, size.height - cornerLen),
      paint,
    );

    // Pulsing glow when analyzing
    if (isAnalyzing) {
      final glowPaint = Paint()
        ..color = AppColors.neon500.withValues(alpha: 0.1 + progress * 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(r),
        ),
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ScanFramePainter old) =>
      old.progress != progress || old.isAnalyzing != isAnalyzing;
}
