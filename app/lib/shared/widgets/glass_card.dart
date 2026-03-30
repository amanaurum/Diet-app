import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/animations.dart';

/// Premium glassmorphism card with blur, gradient border, and inner glow.
///
/// The core visual building block of the dark premium design.
/// Uses [BackdropFilter] for real blur and a [ShaderMask] gradient border.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final double blur;
  final Color? backgroundColor;
  final Gradient? borderGradient;
  final List<BoxShadow>? glow;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.blur = AppColors.glassBlurLight,
    this.backgroundColor,
    this.borderGradient,
    this.glow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.glassBg;
    final border = borderGradient ?? AppColors.glassBorderGradient;

    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: AppColors.glassBorder, width: 1),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );

    // Gradient border overlay
    card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: border,
        boxShadow: glow,
      ),
      padding: const EdgeInsets.all(1), // border width
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(borderRadius - 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius - 1),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      return _TappableGlassCard(onTap: onTap!, child: card);
    }
    return card;
  }
}

/// Adds press animation (scale down) and haptic feedback to glass cards.
class _TappableGlassCard extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const _TappableGlassCard({required this.onTap, required this.child});

  @override
  State<_TappableGlassCard> createState() => _TappableGlassCardState();
}

class _TappableGlassCardState extends State<_TappableGlassCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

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
      end: AppAnimations.tapScale,
    ).animate(CurvedAnimation(parent: _ctrl, curve: AppAnimations.decelerate));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
        child: widget.child,
      ),
    );
  }
}
