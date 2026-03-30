import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/animations.dart';
import '../../../shared/widgets/animated_counter.dart';

/// Level progress bar with glow effect.
class XpBar extends StatelessWidget {
  final int level;
  final int xpInLevel;
  final int xpForNextLevel;
  final int totalXp;

  const XpBar({
    super.key,
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
    required this.totalXp,
  });

  double get _progress =>
      xpForNextLevel > 0 ? (xpInLevel / xpForNextLevel).clamp(0.0, 1.0) : 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surface300, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Level badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppColors.neonGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Lv $level',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.surface0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    AnimatedCounter.integer(
                      value: totalXp,
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.neon500,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      ' XP',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$xpInLevel / $xpForNextLevel',
                style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar with glow
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: _progress),
              duration: AppAnimations.ring,
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => Stack(
                children: [
                  // Track
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.surface300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  // Fill with gradient
                  FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: AppColors.neonGradient,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.neon500.withValues(alpha: 0.4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
