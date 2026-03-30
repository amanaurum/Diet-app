import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';

// ── Models ───────────────────────────────────────────────────────────────────

class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String category;
  final int xpReward;
  final bool unlocked;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.xpReward,
    required this.unlocked,
  });

  factory Achievement.fromJson(Map<String, dynamic> j) => Achievement(
    id: j['id'] as String,
    name: j['name'] as String,
    description: j['description'] as String,
    icon: j['icon'] as String? ?? '🏆',
    category: j['category'] as String? ?? 'general',
    xpReward: j['xp_reward'] as int? ?? 0,
    unlocked: j['unlocked'] as bool? ?? false,
  );
}

class GamificationStats {
  final int currentStreak;
  final int longestStreak;
  final int totalXp;
  final int level;
  final int xpInLevel;
  final int xpForNextLevel;
  final List<Achievement> unlockedAchievements;
  final List<Achievement> allAchievements;

  const GamificationStats({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalXp = 0,
    this.level = 1,
    this.xpInLevel = 0,
    this.xpForNextLevel = 50,
    this.unlockedAchievements = const [],
    this.allAchievements = const [],
  });

  factory GamificationStats.fromJson(Map<String, dynamic> j) {
    final unlocked = (j['unlocked_achievements'] as List?)
        ?.map((a) => Achievement.fromJson(a as Map<String, dynamic>))
        .toList() ?? [];
    final all = (j['all_achievements'] as List?)
        ?.map((a) => Achievement.fromJson(a as Map<String, dynamic>))
        .toList() ?? [];

    return GamificationStats(
      currentStreak: j['current_streak'] as int? ?? 0,
      longestStreak: j['longest_streak'] as int? ?? 0,
      totalXp: j['total_xp'] as int? ?? 0,
      level: j['level'] as int? ?? 1,
      xpInLevel: j['xp_in_level'] as int? ?? 0,
      xpForNextLevel: j['xp_for_next_level'] as int? ?? 50,
      unlockedAchievements: unlocked,
      allAchievements: all,
    );
  }

  double get levelProgress =>
      xpForNextLevel > 0 ? xpInLevel / xpForNextLevel : 0.0;
}

// ── Provider ─────────────────────────────────────────────────────────────────

final gamificationProvider = FutureProvider<GamificationStats>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return const GamificationStats();

  // TODO: Replace with actual API call when backend is deployed
  // final response = await http.get('/gamification/stats');
  // return GamificationStats.fromJson(response.data);

  // Placeholder: return defaults until backend is connected
  return const GamificationStats();
});
