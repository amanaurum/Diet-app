import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';

enum ThaliButtonVariant { primary, secondary, ghost, destructive }
enum ThaliButtonSize { sm, md, lg }

/// The primary button component for the Thali app.
/// Supports loading state, haptic feedback, spring press animation.
class ThaliButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final ThaliButtonVariant variant;
  final ThaliButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? icon;
  final Widget? leadingIcon;

  const ThaliButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = ThaliButtonVariant.primary,
    this.size = ThaliButtonSize.md,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.leadingIcon,
  });

  @override
  State<ThaliButton> createState() => _ThaliButtonState();
}

class _ThaliButtonState extends State<ThaliButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _controller.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
    if (!widget.isLoading) widget.onTap?.call();
  }

  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onTap == null || widget.isLoading;

    return GestureDetector(
      onTapDown: isDisabled ? null : _onTapDown,
      onTapUp: isDisabled ? null : _onTapUp,
      onTapCancel: isDisabled ? null : _onTapCancel,
      child: AnimatedScale(
        scale: isDisabled ? 1.0 : _scale.value,
        duration: const Duration(milliseconds: 150),
        child: AnimatedBuilder(
          animation: _scale,
          builder: (context, _) => _buildButton(isDisabled),
        ),
      ),
    );
  }

  Widget _buildButton(bool isDisabled) {
    final height = switch (widget.size) {
      ThaliButtonSize.sm => 40.0,
      ThaliButtonSize.md => 52.0,
      ThaliButtonSize.lg => 60.0,
    };

    final textStyle = switch (widget.size) {
      ThaliButtonSize.sm => AppTypography.labelMd,
      ThaliButtonSize.md => AppTypography.labelLg,
      ThaliButtonSize.lg => AppTypography.labelLg.copyWith(fontSize: 17),
    };

    BoxDecoration decoration;
    Color textColor;

    if (isDisabled) {
      decoration = BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(999),
      );
      textColor = AppColors.neutral300;
    } else {
      switch (widget.variant) {
        case ThaliButtonVariant.primary:
          decoration = BoxDecoration(
            gradient: AppColors.neonGradient,
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            boxShadow: AppColors.neonGlow(opacity: 0.35, blur: 16),
          );
          textColor = AppColors.surface0;
        case ThaliButtonVariant.secondary:
          decoration = BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.neon500, width: 1.5),
          );
          textColor = AppColors.neon500;
        case ThaliButtonVariant.ghost:
          decoration = const BoxDecoration();
          textColor = AppColors.textSecondary;
        case ThaliButtonVariant.destructive:
          decoration = BoxDecoration(
            color: AppColors.error500,
            borderRadius: BorderRadius.circular(999),
          );
          textColor = Colors.white;
      }
    }

    Widget content = widget.isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leadingIcon != null) ...[
                widget.leadingIcon!,
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: textStyle.copyWith(color: textColor),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                widget.icon!,
              ],
            ],
          );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: height,
      width: widget.isFullWidth ? double.infinity : null,
      padding: widget.isFullWidth
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 24),
      decoration: decoration,
      child: Center(child: content),
    );
  }
}
