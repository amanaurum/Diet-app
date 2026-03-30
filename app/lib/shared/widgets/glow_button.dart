import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/theme/animations.dart';

/// Premium gradient button with outer glow, press animation, and haptic feedback.
///
/// The primary call-to-action across the app. Feels alive and responsive.
class GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Gradient? gradient;
  final List<BoxShadow>? glow;
  final double height;
  final double borderRadius;
  final bool isLoading;
  final bool expand;

  const GlowButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.gradient,
    this.glow,
    this.height = 56,
    this.borderRadius = 999,
    this.isLoading = false,
    this.expand = true,
  });

  /// Secondary / outline variant
  const GlowButton.outline({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.height = 52,
    this.borderRadius = 999,
    this.isLoading = false,
    this.expand = true,
  })  : gradient = null,
        glow = null;

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  bool get _isOutline => widget.gradient == null && widget.glow == null;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppAnimations.fast,
      reverseDuration: AppAnimations.normal,
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: AppAnimations.pressScale,
    ).animate(CurvedAnimation(parent: _ctrl, curve: AppAnimations.decelerate));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap == null || widget.isLoading) return;
    _ctrl.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails _) {
    _ctrl.reverse();
    if (widget.onTap != null && !widget.isLoading) {
      widget.onTap!();
    }
  }

  void _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    final grad = widget.gradient ?? AppColors.neonGradient;
    final glowShadows = widget.glow ?? AppColors.neonGlow(opacity: 0.4, blur: 24);
    final disabled = widget.onTap == null || widget.isLoading;

    return AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedOpacity(
          opacity: disabled ? 0.5 : 1.0,
          duration: AppAnimations.fast,
          child: Container(
            height: widget.height,
            width: widget.expand ? double.infinity : null,
            padding: widget.expand
                ? null
                : const EdgeInsets.symmetric(horizontal: 28),
            decoration: _isOutline
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(color: AppColors.neon500, width: 1.5),
                  )
                : BoxDecoration(
                    gradient: grad,
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    boxShadow: disabled ? null : glowShadows,
                  ),
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: _isOutline ? AppColors.neon500 : AppColors.surface0,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            size: 20,
                            color: _isOutline ? AppColors.neon500 : AppColors.surface0,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.label,
                          style: AppTypography.labelLg.copyWith(
                            color: _isOutline ? AppColors.neon500 : AppColors.surface0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
