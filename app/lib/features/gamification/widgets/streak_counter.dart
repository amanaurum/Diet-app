import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/animations.dart';
import '../../../shared/widgets/animated_counter.dart';

/// Animated flame + streak number with pulse on active streak.
class StreakCounter extends StatelessWidget {
  final int streak;
  final bool compact;

  const StreakCounter({
    super.key,
    required this.streak,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasStreak = streak > 0;
    final color = hasStreak ? AppColors.saffron500 : AppColors.textTertiary;

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: hasStreak
              ? AppColors.saffron500.withValues(alpha: 0.12)
              : AppColors.surface200,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: hasStreak
                ? AppColors.saffron500.withValues(alpha: 0.25)
                : AppColors.surface300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasStreak ? '🔥' : '🌙',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(width: 4),
            AnimatedCounter.integer(
              value: streak,
              style: AppTypography.labelSm.copyWith(color: color),
              suffix: ' day streak',
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surface300, width: 0.5),
      ),
      child: Column(
        children: [
          // Flame icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1.0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
            child: Text(
              _flameEmoji,
              style: const TextStyle(fontSize: 36),
            ),
          ),
          const SizedBox(height: 8),
          // Streak number
          AnimatedCounter.integer(
            value: streak,
            style: AppTypography.numericHero.copyWith(
              color: color,
              fontSize: 40,
            ),
            duration: AppAnimations.countUp,
          ),
          Text(
            'day streak',
            style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
          ),
          if (!hasStreak) ...[
            const SizedBox(height: 8),
            Text(
              'Start your streak today!',
              style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ],
      ),
    );
  }

  String get _flameEmoji {
    if (streak == 0) return '🌙';
    if (streak < 7) return '🔥';
    if (streak < 14) return '🔥🔥';
    if (streak < 30) return '🔥🔥🔥';
    return '🏆';
  }
}
