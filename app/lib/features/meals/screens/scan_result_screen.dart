import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/animations.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/glow_button.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/animated_counter.dart';
import '../../../shared/widgets/celebration_overlay.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

/// Premium scan result screen with glass cards, animated numbers, and celebration.
class ScanResultScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> scanData;
  const ScanResultScreen({super.key, required this.scanData});

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  String _selectedMeal = 'lunch';
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.scanData;
    final foodName = data['food_name'] as String? ?? 'Unknown food';
    final calories = data['calories'] as int? ?? 0;
    final proteinG = (data['protein_g'] as num?)?.toDouble() ?? 0.0;
    final carbsG = (data['carbs_g'] as num?)?.toDouble() ?? 0.0;
    final fatG = (data['fat_g'] as num?)?.toDouble() ?? 0.0;
    final fiberG = (data['fiber_g'] as num?)?.toDouble() ?? 0.0;

    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
            size: 20, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Scan Result',
          style: AppTypography.headingLg.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Food name hero card
                  GlassCard(
                    glow: AppColors.neonGlow(opacity: 0.15, blur: 20),
                    child: Row(
                      children: [
                        const Text('🍱', style: TextStyle(fontSize: 32)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                foodName,
                                style: AppTypography.headingMd.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Identified by AI',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.neon500.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.neon500.withValues(alpha: 0.3),
                            ),
                          ),
                          child: AnimatedCounter.integer(
                            value: calories,
                            style: AppTypography.labelMd.copyWith(color: AppColors.neon500),
                            suffix: ' kcal',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Macro breakdown with progress rings
                  Text('Nutrition Breakdown',
                    style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _MacroCard(
                        label: 'Protein',
                        value: proteinG,
                        gradient: AppColors.proteinGradient,
                      ),
                      const SizedBox(width: 10),
                      _MacroCard(
                        label: 'Carbs',
                        value: carbsG,
                        gradient: AppColors.carbGradient,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _MacroCard(
                        label: 'Fat',
                        value: fatG,
                        gradient: AppColors.fatGradient,
                      ),
                      const SizedBox(width: 10),
                      _MacroCard(
                        label: 'Fiber',
                        value: fiberG,
                        gradient: AppColors.fiberGradient,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Meal type selector
                  Text('Add to meal',
                    style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'breakfast', 'mid_morning', 'lunch', 'high_tea', 'dinner', 'post_dinner',
                    ].map((meal) {
                      final isSelected = _selectedMeal == meal;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedMeal = meal),
                        child: AnimatedContainer(
                          duration: AppAnimations.fast,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.neon500.withValues(alpha: 0.12)
                                : AppColors.surface100,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected ? AppColors.neon500 : AppColors.surface300,
                              width: isSelected ? 1.5 : 0.5,
                            ),
                          ),
                          child: Text(
                            meal.replaceAll('_', ' '),
                            style: AppTypography.labelMd.copyWith(
                              color: isSelected ? AppColors.neon500 : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // AI confidence note
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.surface300, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: AppColors.textTertiary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Values are AI estimates. Actual nutrition may vary based on recipe and portion size.',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Confirm button with glow
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
            child: GlowButton(
              label: 'Log this meal',
              icon: Icons.check_rounded,
              isLoading: _isSaving,
              onTap: () => _saveLog(context, ref, {
                'food_name': foodName,
                'calories': calories,
                'protein_g': proteinG,
                'carbs_g': carbsG,
                'fat_g': fatG,
                'fiber_g': fiberG,
              }),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLog(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> data,
  ) async {
    setState(() => _isSaving = true);
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;
    final supabase = ref.read(supabaseProvider);
    await supabase.from('meal_logs').insert({
      'user_id': authUser.id,
      'meal_type': _selectedMeal,
      'food_name': data['food_name'],
      'quantity': 1.0,
      'unit': 'serving',
      'calories': data['calories'],
      'protein_g': data['protein_g'],
      'carbs_g': data['carbs_g'],
      'fat_g': data['fat_g'],
      'fiber_g': data['fiber_g'],
      'logged_at': DateTime.now().toUtc().toIso8601String(),
    });
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      CelebrationOverlay.show(context);
      context.go(AppRoutes.home);
    }
  }
}

/// Glass macro card with progress ring and animated counter.
class _MacroCard extends StatelessWidget {
  final String label;
  final double value;
  final Gradient gradient;

  const _MacroCard({
    required this.label,
    required this.value,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surface300, width: 0.5),
        ),
        child: Row(
          children: [
            ProgressRing(
              progress: (value / 100).clamp(0.0, 1.0),
              size: 40,
              strokeWidth: 4,
              gradient: gradient,
              showLabel: false,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedCounter(
                  value: value,
                  style: AppTypography.numericMd.copyWith(fontWeight: FontWeight.w700),
                  suffix: 'g',
                ),
                Text(label,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
