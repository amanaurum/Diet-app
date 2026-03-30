import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../providers/gamification_provider.dart';
import '../widgets/xp_bar.dart';
import '../widgets/streak_counter.dart';

/// Achievement gallery with locked/unlocked badge states.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(gamificationProvider);

    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Achievements',
          style: AppTypography.headingLg.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neon500)),
        error: (e, _) => Center(
          child: Text('Error: $e',
            style: AppTypography.bodyMd.copyWith(color: AppColors.error500),
          ),
        ),
        data: (stats) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Streak + XP bar
              StreakCounter(streak: stats.currentStreak),
              const SizedBox(height: 16),
              XpBar(
                level: stats.level,
                xpInLevel: stats.xpInLevel,
                xpForNextLevel: stats.xpForNextLevel,
                totalXp: stats.totalXp,
              ),
              const SizedBox(height: 24),

              // Achievement categories
              Text('All Achievements',
                style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              // Group by category
              ..._buildCategoryGroups(stats.allAchievements),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCategoryGroups(List<Achievement> achievements) {
    final grouped = <String, List<Achievement>>{};
    for (final a in achievements) {
      grouped.putIfAbsent(a.category, () => []).add(a);
    }

    if (grouped.isEmpty) {
      return [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                const Text('🏆', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 16),
                Text(
                  'Start logging meals to unlock achievements!',
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return grouped.entries.map((entry) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.key.toUpperCase(),
            style: AppTypography.labelSm.copyWith(
              color: AppColors.textTertiary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          ...entry.value.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _AchievementCard(achievement: a),
          )),
          const SizedBox(height: 16),
        ],
      );
    }).toList();
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.unlocked;

    return AnimatedOpacity(
      opacity: unlocked ? 1.0 : 0.5,
      duration: const Duration(milliseconds: 300),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unlocked
              ? AppColors.neon500.withValues(alpha: 0.06)
              : AppColors.surface100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unlocked
                ? AppColors.neon500.withValues(alpha: 0.2)
                : AppColors.surface300,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: unlocked
                    ? AppColors.neon500.withValues(alpha: 0.12)
                    : AppColors.surface200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  achievement.icon,
                  style: TextStyle(fontSize: unlocked ? 22 : 18),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.name,
                    style: AppTypography.labelMd.copyWith(
                      color: unlocked ? AppColors.textPrimary : AppColors.textTertiary,
                    ),
                  ),
                  Text(
                    achievement.description,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            // XP badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: unlocked
                    ? AppColors.neon500.withValues(alpha: 0.12)
                    : AppColors.surface200,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '+${achievement.xpReward} XP',
                style: AppTypography.labelSm.copyWith(
                  color: unlocked ? AppColors.neon500 : AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
