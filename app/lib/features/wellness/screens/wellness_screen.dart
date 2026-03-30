import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';

// ── Mood Provider ────────────────────────────────────────────────────────────

final todayMoodProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return null;
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final res = await sp
      .from('mood_logs')
      .select()
      .eq('user_id', uid)
      .gte('logged_at', '${today}T00:00:00')
      .order('logged_at', ascending: false)
      .limit(1)
      .maybeSingle();
  return res;
});

// ── Screen ───────────────────────────────────────────────────────────────────

class WellnessScreen extends ConsumerStatefulWidget {
  const WellnessScreen({super.key});

  @override
  ConsumerState<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends ConsumerState<WellnessScreen> {
  bool _breathingActive = false;
  int _breathPhase = 0; // 0=inhale, 1=hold, 2=exhale
  String _breathLabel = 'Start';

  // ── Breathing Exercise (4-7-8 technique) ─────────────────────────────────

  Future<void> _startBreathing() async {
    setState(() => _breathingActive = true);
    HapticFeedback.mediumImpact();

    for (int cycle = 0; cycle < 4; cycle++) {
      if (!_breathingActive || !mounted) break;
      // Inhale 4s
      setState(() { _breathPhase = 0; _breathLabel = 'Breathe In...'; });
      await Future.delayed(const Duration(seconds: 4));
      if (!_breathingActive || !mounted) break;
      // Hold 7s
      setState(() { _breathPhase = 1; _breathLabel = 'Hold...'; });
      await Future.delayed(const Duration(seconds: 7));
      if (!_breathingActive || !mounted) break;
      // Exhale 8s
      setState(() { _breathPhase = 2; _breathLabel = 'Breathe Out...'; });
      await Future.delayed(const Duration(seconds: 8));
    }
    if (mounted) {
      setState(() { _breathingActive = false; _breathLabel = 'Done \u{2705}'; });
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _breathLabel = 'Start');
    }
  }

  // ── Log Mood ─────────────────────────────────────────────────────────────

  Future<void> _logMood(String mood, int score) async {
    HapticFeedback.lightImpact();
    try {
      final sp = ref.read(supabaseProvider);
      await sp.from('mood_logs').insert({
        'user_id': sp.auth.currentUser!.id,
        'mood': mood,
        'score': score,
        'logged_at': DateTime.now().toUtc().toIso8601String(),
      });
      ref.invalidate(todayMoodProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mood logged: $mood')),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final moodAsync = ref.watch(todayMoodProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Wellness Hub', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Daily mood check
            Text('\u{1F60A} How are you feeling?', style: AppTypography.labelLg),
            const SizedBox(height: 10),
            moodAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (mood) {
                if (mood != null) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.leaf50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Today's mood: ${mood['mood'] ?? '?'} \u{2014} logged!",
                      style: AppTypography.bodyMd.copyWith(color: AppColors.leaf600),
                    ),
                  );
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MoodButton(emoji: '\u{1F604}', label: 'Great', onTap: () => _logMood('great', 5)),
                    _MoodButton(emoji: '\u{1F642}', label: 'Good', onTap: () => _logMood('good', 4)),
                    _MoodButton(emoji: '\u{1F610}', label: 'Okay', onTap: () => _logMood('okay', 3)),
                    _MoodButton(emoji: '\u{1F614}', label: 'Low', onTap: () => _logMood('low', 2)),
                    _MoodButton(emoji: '\u{1F62B}', label: 'Stressed', onTap: () => _logMood('stressed', 1)),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Breathing exercise
            Text('\u{1F32C}\u{FE0F} Pranayama (4-7-8 Breathing)', style: AppTypography.labelLg),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _breathingActive ? () => setState(() => _breathingActive = false) : _startBreathing,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _breathPhase == 0
                        ? [const Color(0xFFE8F4FD), const Color(0xFFBBDEFB)]
                        : _breathPhase == 1
                            ? [const Color(0xFFFFF8E1), const Color(0xFFFFF3C4)]
                            : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _breathingActive ? _breathLabel : '\u{1F9D8} Tap to Begin',
                        style: AppTypography.headingMd.copyWith(
                          color: _breathPhase == 0
                              ? AppColors.info500
                              : _breathPhase == 1
                                  ? AppColors.turmeric500
                                  : AppColors.leaf500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _breathingActive ? 'Tap to stop' : '4-7-8 technique \u{2022} 4 cycles',
                        style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick wellness actions
            Text('\u{1F3AF} Quick Wellness Actions', style: AppTypography.labelLg),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                _WellnessCard(
                  emoji: '\u{1F9D8}',
                  title: 'Meditation',
                  subtitle: '5 min mindful sit',
                  color: AppColors.info500,
                  onTap: () => context.push(AppRoutes.coach),
                ),
                _WellnessCard(
                  emoji: '\u{1F3CB}\u{FE0F}',
                  title: 'Stretching',
                  subtitle: 'Desk worker routine',
                  color: AppColors.saffron500,
                  onTap: () => context.push(AppRoutes.coach),
                ),
                _WellnessCard(
                  emoji: '\u{1F634}',
                  title: 'Sleep Check',
                  subtitle: 'Log tonight\'s sleep',
                  color: AppColors.neutral600,
                  onTap: () => context.push(AppRoutes.wearables),
                ),
                _WellnessCard(
                  emoji: '\u{1F4AA}',
                  title: 'Body Scan',
                  subtitle: 'AI physique analysis',
                  color: AppColors.error500,
                  onTap: () => context.push(AppRoutes.bodyScan),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Daily wellness tips
            Text('\u{1F4A1} Daily Tips', style: AppTypography.labelLg),
            const SizedBox(height: 10),
            ..._wellnessTips.map((tip) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tip.color.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tip.color.withValues(alpha: 0.15)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tip.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tip.title, style: AppTypography.labelMd.copyWith(color: tip.color)),
                        const SizedBox(height: 2),
                        Text(tip.body, style: AppTypography.bodySm.copyWith(color: AppColors.neutral600)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

// ── Data ──────────────────────────────────────────────────────────────────────

class _WellnessTip {
  final String emoji;
  final String title;
  final String body;
  final Color color;
  const _WellnessTip(this.emoji, this.title, this.body, this.color);
}

const _wellnessTips = [
  _WellnessTip(
    '\u{1F6B6}',
    'Walk After Meals',
    '15-min post-dinner walk lowers blood sugar spikes by 30%. Even 10 min helps!',
    AppColors.leaf500,
  ),
  _WellnessTip(
    '\u{1F4F5}',
    'Digital Sunset',
    'No screens 1 hour before bed. Blue light suppresses melatonin. Try reading or journaling.',
    AppColors.info500,
  ),
  _WellnessTip(
    '\u{1F9D8}',
    'Morning Pranayama',
    '5 min of Anulom Vilom (alternate nostril breathing) reduces cortisol and sets a calm tone for the day.',
    AppColors.saffron500,
  ),
  _WellnessTip(
    '\u{1F3CB}\u{FE0F}',
    'Posture Check',
    'Sit tall, shoulders back, chin tucked. Set an hourly reminder. Your spine will thank you!',
    AppColors.turmeric500,
  ),
  _WellnessTip(
    '\u{1F4A7}',
    'Hydrate First',
    'Drink a glass of warm water with lemon first thing in the morning. Kickstarts metabolism.',
    AppColors.info500,
  ),
];

// ── Widgets ──────────────────────────────────────────────────────────────────

class _MoodButton extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  const _MoodButton({required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.neutral200),
            ),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTypography.bodySm.copyWith(fontSize: 10, color: AppColors.neutral600)),
        ],
      ),
    );
  }
}

class _WellnessCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _WellnessCard({required this.emoji, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(title, style: AppTypography.labelMd.copyWith(color: color)),
            Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
