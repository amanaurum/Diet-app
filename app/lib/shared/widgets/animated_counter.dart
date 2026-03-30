import 'package:flutter/material.dart';
import '../../core/theme/animations.dart';
import '../../core/theme/typography.dart';

/// Animated number counter that smoothly counts up/down to a target value.
///
/// Used for calories, steps, macros, XP — any number that should feel alive.
/// Numbers increment dynamically with configurable format and style.
class AnimatedCounter extends StatelessWidget {
  final num value;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final String Function(num)? formatter;
  final String? prefix;
  final String? suffix;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = AppAnimations.countUp,
    this.curve = Curves.easeOutCubic,
    this.formatter,
    this.prefix,
    this.suffix,
  });

  /// Integer counter (no decimals)
  const AnimatedCounter.integer({
    super.key,
    required int this.value,
    this.style,
    this.duration = AppAnimations.countUp,
    this.curve = Curves.easeOutCubic,
    this.prefix,
    this.suffix,
  }) : formatter = null;

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? AppTypography.numericLg;

    return TweenAnimationBuilder<num>(
      tween: _NumTween(begin: 0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, _) {
        String text;
        if (formatter != null) {
          text = formatter!(animatedValue);
        } else if (value is int) {
          text = animatedValue.round().toString();
        } else {
          text = animatedValue.toStringAsFixed(1);
        }

        if (prefix != null) text = '$prefix$text';
        if (suffix != null) text = '$text$suffix';

        return Text(text, style: textStyle);
      },
    );
  }
}

/// Custom Tween for num that handles both int and double smoothly.
class _NumTween extends Tween<num> {
  _NumTween({required num begin, required num end})
      : super(begin: begin, end: end);

  @override
  num lerp(double t) => begin! + (end! - begin!) * t;
}
