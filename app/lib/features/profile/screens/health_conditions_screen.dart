import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

// ── Health condition definitions ──────────────────────────────────────────────

class HealthCondition {
  final String id;
  final String emoji;
  final String name;
  final String description;

  const HealthCondition({
    required this.id,
    required this.emoji,
    required this.name,
    required this.description,
  });
}

const List<HealthCondition> kHealthConditions = [
  HealthCondition(
    id: 'diabetes',
    emoji: '🩸',
    name: 'Diabetes / Pre-diabetes',
    description:
        'We\'ll show GI scores and flag high-sugar foods',
  ),
  HealthCondition(
    id: 'pcod',
    emoji: '🔄',
    name: 'PCOD / PCOS',
    description:
        'Hormone-supportive meal timing and anti-inflammatory scoring',
  ),
  HealthCondition(
    id: 'hypothyroid',
    emoji: '🦋',
    name: 'Hypothyroid',
    description:
        'We\'ll flag goitrogen-heavy foods and track iodine',
  ),
  HealthCondition(
    id: 'hypertension',
    emoji: '💓',
    name: 'Hypertension',
    description:
        'Sodium tracking and DASH diet Indian adaptation',
  ),
  HealthCondition(
    id: 'fatty_liver',
    emoji: '🫀',
    name: 'Fatty Liver',
    description:
        'We\'ll flag high-fructose days and suggest liver-friendly foods',
  ),
  HealthCondition(
    id: 'building_muscle',
    emoji: '💪',
    name: 'Building Muscle',
    description:
        'Higher protein targets, post-workout meal emphasis',
  ),
  HealthCondition(
    id: 'pregnancy',
    emoji: '🤰',
    name: 'Pregnancy',
    description:
        'Iron, folate, calcium emphasis. Consult your doctor too',
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────

class HealthConditionsScreen extends ConsumerStatefulWidget {
  const HealthConditionsScreen({super.key});

  @override
  ConsumerState<HealthConditionsScreen> createState() =>
      _HealthConditionsScreenState();
}

class _HealthConditionsScreenState
    extends ConsumerState<HealthConditionsScreen> {
  Set<String> _selected = {};
  bool _isSaving = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadExistingConditions();
  }

  Future<void> _loadExistingConditions() async {
    final profile = await ref.read(userProfileProvider.future);
    if (profile != null && mounted) {
      setState(() {
        _selected = profile.medicalConditions.toSet();
        _loaded = true;
      });
    } else if (mounted) {
      setState(() => _loaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 20, color: AppColors.neutral700),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('My Health Profile', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: !_loaded
          ? const Center(
              child:
                  CircularProgressIndicator(color: AppColors.saffron500))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    children: [
                      // Header
                      Text(
                        'Any health conditions?',
                        style: AppTypography.displayLg,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "We'll customize your nutrition plan based on your conditions",
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.neutral500),
                      ),
                      const SizedBox(height: 28),

                      // Condition cards
                      ...kHealthConditions.map(
                        (condition) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ConditionCard(
                            condition: condition,
                            isSelected:
                                _selected.contains(condition.id),
                            onChanged: (selected) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (selected) {
                                  _selected.add(condition.id);
                                } else {
                                  _selected.remove(condition.id);
                                }
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Doctor note
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.info100,
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: AppColors.info500.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ℹ️',
                                style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'This is for personalization only. Always consult your doctor for medical advice.',
                                style: AppTypography.bodySm.copyWith(
                                    color: AppColors.info500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),

                // Save button — pinned at bottom
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                  child: ThaliButton(
                    label: 'Save Health Profile',
                    isLoading: _isSaving,
                    onTap: _save,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final supabase = ref.read(supabaseProvider);
      final authUser = ref.read(authProvider).value;
      if (authUser == null) throw Exception('Not authenticated');

      await supabase.from('users').update({
        'medical_conditions': _selected.toList(),
      }).eq('id', authUser.id);

      // Refresh profile provider
      ref.invalidate(userProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Health profile saved',
              style:
                  AppTypography.bodyMd.copyWith(color: Colors.white),
            ),
            backgroundColor: AppColors.leaf500,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: ${e.toString()}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

// ── Condition card widget ─────────────────────────────────────────────────────

class _ConditionCard extends StatelessWidget {
  final HealthCondition condition;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  const _ConditionCard({
    required this.condition,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isSelected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.saffron500.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.saffron500
                : AppColors.neutral100,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.saffron100
                    : AppColors.neutral50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(condition.emoji,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    condition.name,
                    style: AppTypography.labelLg.copyWith(
                      color: isSelected
                          ? AppColors.saffron600
                          : AppColors.neutral900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    condition.description,
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral500),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Toggle switch
            Switch.adaptive(
              value: isSelected,
              onChanged: onChanged,
              activeThumbColor: AppColors.saffron500,
              activeTrackColor: AppColors.saffron200,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable multi-select widget for onboarding ───────────────────────────────
// This is exposed so the onboarding screen can embed it.

class HealthConditionsSelector extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  const HealthConditionsSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...kHealthConditions.map(
          (condition) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ConditionCard(
              condition: condition,
              isSelected: selected.contains(condition.id),
              onChanged: (isSelected) {
                final updated = Set<String>.from(selected);
                if (isSelected) {
                  updated.add(condition.id);
                } else {
                  updated.remove(condition.id);
                }
                onChanged(updated);
              },
            ),
          ),
        ),
        // "None of the above" option
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            // Clear all selections
            onChanged({});
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: selected.isEmpty
                  ? AppColors.saffron500.withValues(alpha: 0.08)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected.isEmpty
                    ? AppColors.saffron500
                    : AppColors.neutral100,
                width: selected.isEmpty ? 2.0 : 1.0,
              ),
            ),
            child: Row(
              children: [
                const Text('✅', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'None of the above',
                    style: AppTypography.labelLg.copyWith(
                      color: selected.isEmpty
                          ? AppColors.saffron600
                          : AppColors.neutral700,
                    ),
                  ),
                ),
                if (selected.isEmpty)
                  const Icon(Icons.check_circle,
                      color: AppColors.saffron500, size: 22),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
