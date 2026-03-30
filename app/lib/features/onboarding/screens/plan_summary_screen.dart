import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/thali_button.dart';
import '../providers/onboarding_provider.dart';

class PlanSummaryScreen extends ConsumerWidget {
  const PlanSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final profile = state.buildProfile('', null, null); // targets only, id unused

    final targets = profile.targets;
    final calories = targets?.calories.round() ?? 1800;
    final protein  = targets?.proteinG.round() ?? 80;
    final carbs    = targets?.carbsG.round() ?? 220;
    final fat      = targets?.fatG.round() ?? 55;
    final fiber    = targets?.fiberG.round() ?? 30;
    final water    = ((targets?.waterMl ?? 2500) / 1000).toStringAsFixed(1);

    final weeksToGoal = profile.estimatedWeeksToGoal;
    final goalLabel = switch (state.goal) {
      'lose_weight'  => 'Lose ${profile.kgToGoal.toStringAsFixed(1)} kg',
      'gain_muscle'  => 'Build muscle',
      'maintain'     => 'Stay healthy',
      _              => 'Reach your goal',
    };

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    // Celebration
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        gradient: AppColors.saffronGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x40F4880A),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('✨', style: TextStyle(fontSize: 38)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Your plan is ready!',
                      style: AppTypography.displayLg,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Personalized for ${profile.firstName} • ${profile.bmiCategory} BMI',
                      style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // Daily calorie card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.saffronGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33F4880A),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Daily Calorie Target',
                            style: AppTypography.labelMd.copyWith(color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$calories kcal',
                            style: AppTypography.numericXL.copyWith(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(profile.tdee ?? calories).round()} kcal maintenance',
                            style: AppTypography.bodySm.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Macro grid
                    Row(
                      children: [
                        _MacroTile(label: 'Protein', value: '${protein}g', emoji: '🥩', gradient: AppColors.proteinGradient),
                        const SizedBox(width: 12),
                        _MacroTile(label: 'Carbs', value: '${carbs}g', emoji: '🍚', gradient: AppColors.carbGradient),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _MacroTile(label: 'Fat', value: '${fat}g', emoji: '🥑', gradient: AppColors.fatGradient),
                        const SizedBox(width: 12),
                        _MacroTile(label: 'Fiber', value: '${fiber}g', emoji: '🥦', gradient: AppColors.fiberGradient),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Stats row
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.neutral50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          _StatTile(label: 'Water goal', value: '${water}L', icon: '💧'),
                          _StatTile(label: 'Goal', value: goalLabel, icon: '🎯'),
                          if (weeksToGoal > 0 && weeksToGoal < 200)
                            _StatTile(label: 'Timeline', value: '${weeksToGoal}w', icon: '📅'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Tips
                    _TipCard(
                      icon: '🧘',
                      title: 'Indian Diet Tips',
                      tips: [
                        'Start with a warm glass of water + lemon each morning',
                        'Dal-rice or roti-sabzi forms a complete protein together',
                        'Use ghee in moderation — it aids fat-soluble vitamin absorption',
                        'Avoid packaged namkeen and biscuits for snacks',
                      ],
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Column(
                children: [
                  ThaliButton(
                    label: 'Start My Journey 🚀',
                    onTap: () => context.go(AppRoutes.home),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your plan adapts as you log meals and track progress',
                    style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  final LinearGradient gradient;

  const _MacroTile({
    required this.label,
    required this.value,
    required this.emoji,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.neutral100),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTypography.numericMd.copyWith(fontWeight: FontWeight.w700)),
                Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String icon;

  const _StatTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
          Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String icon;
  final String title;
  final List<String> tips;

  const _TipCard({required this.icon, required this.title, required this.tips});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.saffron50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.saffron100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(title, style: AppTypography.labelMd.copyWith(color: AppColors.saffron600)),
            ],
          ),
          const SizedBox(height: 10),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppColors.saffron500, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      tip,
                      style: AppTypography.bodySm.copyWith(color: AppColors.neutral700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
