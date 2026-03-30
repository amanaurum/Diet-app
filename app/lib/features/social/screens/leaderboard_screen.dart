import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/animations.dart';
import '../../../shared/widgets/animated_counter.dart';

/// Weekly leaderboard with rank cards, animated progress bars, and glow borders.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _metric = 'calories';

  // Placeholder data — replaced with API data when backend connected
  final _entries = const <_RankEntry>[
    _RankEntry(rank: 1, name: 'You', value: 1420, isCurrentUser: true),
    _RankEntry(rank: 2, name: 'Priya S.', value: 1380),
    _RankEntry(rank: 3, name: 'Rahul M.', value: 1250),
    _RankEntry(rank: 4, name: 'Anita K.', value: 1100),
    _RankEntry(rank: 5, name: 'Vikram P.', value: 980),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Leaderboard',
          style: AppTypography.headingLg.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Metric selector
            Row(
              children: ['calories', 'steps', 'water'].map((m) {
                final isActive = m == _metric;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _metric = m);
                    },
                    child: AnimatedContainer(
                      duration: AppAnimations.fast,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.neon500.withValues(alpha: 0.12)
                            : AppColors.surface100,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isActive ? AppColors.neon500 : AppColors.surface300,
                          width: isActive ? 1.5 : 0.5,
                        ),
                      ),
                      child: Text(
                        m[0].toUpperCase() + m.substring(1),
                        style: AppTypography.labelMd.copyWith(
                          color: isActive ? AppColors.neon500 : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text('This week',
              style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 20),

            // Rank cards
            for (int i = 0; i < _entries.length; i++) ...[
              _RankCard(entry: _entries[i], metric: _metric),
              if (i < _entries.length - 1) const SizedBox(height: 8),
            ],

            const SizedBox(height: 24),
            // Empty state note
            Center(
              child: Text(
                'Add friends to compete on the leaderboard!',
                style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankEntry {
  final int rank;
  final String name;
  final int value;
  final bool isCurrentUser;

  const _RankEntry({
    required this.rank,
    required this.name,
    required this.value,
    this.isCurrentUser = false,
  });
}

class _RankCard extends StatelessWidget {
  final _RankEntry entry;
  final String metric;

  const _RankCard({required this.entry, required this.metric});

  @override
  Widget build(BuildContext context) {
    final isTop3 = entry.rank <= 3;
    final glowColor = switch (entry.rank) {
      1 => const Color(0xFFFFD700), // Gold
      2 => const Color(0xFFC0C0C0), // Silver
      3 => const Color(0xFFCD7F32), // Bronze
      _ => AppColors.surface300,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: entry.isCurrentUser
            ? AppColors.neon500.withValues(alpha: 0.06)
            : AppColors.surface100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: entry.isCurrentUser
              ? AppColors.neon500.withValues(alpha: 0.25)
              : isTop3
                  ? glowColor.withValues(alpha: 0.3)
                  : AppColors.surface300,
          width: entry.isCurrentUser ? 1.5 : 0.5,
        ),
        boxShadow: isTop3
            ? [BoxShadow(color: glowColor.withValues(alpha: 0.1), blurRadius: 12)]
            : null,
      ),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isTop3 ? glowColor.withValues(alpha: 0.15) : AppColors.surface200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: isTop3
                  ? Text(
                      _rankEmoji(entry.rank),
                      style: const TextStyle(fontSize: 16),
                    )
                  : Text(
                      '#${entry.rank}',
                      style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          // Name
          Expanded(
            child: Text(
              entry.name,
              style: AppTypography.labelMd.copyWith(
                color: entry.isCurrentUser ? AppColors.neon500 : AppColors.textPrimary,
                fontWeight: entry.isCurrentUser ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
          // Value
          AnimatedCounter.integer(
            value: entry.value,
            style: AppTypography.numericMd.copyWith(
              color: entry.isCurrentUser ? AppColors.neon500 : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            _metricUnit(metric),
            style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  String _rankEmoji(int rank) => switch (rank) {
    1 => '🥇',
    2 => '🥈',
    3 => '🥉',
    _ => '#$rank',
  };

  String _metricUnit(String m) => switch (m) {
    'calories' => 'kcal',
    'steps' => 'steps',
    'water' => 'ml',
    _ => '',
  };
}
