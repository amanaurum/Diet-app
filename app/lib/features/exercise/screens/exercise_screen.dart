import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../../features/home/providers/home_provider.dart';
import '../models/exercise_models.dart';
import '../data/exercises_data.dart';
import '../providers/exercise_provider.dart';

class ExerciseScreen extends ConsumerStatefulWidget {
  const ExerciseScreen({super.key});

  @override
  ConsumerState<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends ConsumerState<ExerciseScreen> {
  String _selectedCategory = ExerciseCategories.yoga;

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(todayExerciseProvider);
    final totalBurned = ref.watch(todayCaloriesBurnedProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Exercise', style: AppTypography.headingLg),
        actions: [
          if (totalBurned > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.saffron500,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      '$totalBurned kcal',
                      style: AppTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // ── Today's logs ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Today's Activity", style: AppTypography.headingMd),
                  if (totalBurned > 0)
                    Row(
                      children: [
                        const Text('🔥',
                            style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text(
                          '$totalBurned kcal burned',
                          style: AppTypography.labelSm.copyWith(
                              color: AppColors.saffron600),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 120,
              child: logsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.saffron500),
                ),
                error: (_, __) => const _EmptyActivityState(),
                data: (logs) => logs.isEmpty
                    ? const _EmptyActivityState()
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding:
                            const EdgeInsets.fromLTRB(24, 14, 24, 0),
                        itemCount: logs.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 10),
                        itemBuilder: (_, i) =>
                            _ActivityLogCard(log: logs[i]),
                      ),
              ),
            ),
          ),

          // ── Category tabs ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 28, 0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text('Log Exercise',
                        style: AppTypography.headingMd),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: ExerciseCategories.all.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final cat = ExerciseCategories.all[i];
                        final isSelected =
                            _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(
                                () => _selectedCategory = cat);
                          },
                          child: AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.saffron500
                                  : AppColors.neutral50,
                              borderRadius:
                                  BorderRadius.circular(999),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.saffron500
                                    : AppColors.neutral200,
                              ),
                            ),
                            child: Text(
                              cat,
                              style:
                                  AppTypography.labelSm.copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.neutral600,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Exercise grid ──────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            sliver: SliverGrid(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final exercises =
                      exercisesForCategory(_selectedCategory);
                  if (i >= exercises.length) return null;
                  final exercise = exercises[i];
                  return _ExerciseCard(
                    exercise: exercise,
                    onTap: () =>
                        _showDurationSheet(context, exercise),
                  );
                },
                childCount: exercisesForCategory(_selectedCategory)
                    .length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDurationSheet(BuildContext context, Exercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DurationPickerSheet(exercise: exercise),
    );
  }
}

// ── Empty activity state ──────────────────────────────────────────────────────

class _EmptyActivityState extends StatelessWidget {
  const _EmptyActivityState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.neutral100),
        ),
        child: Row(
          children: [
            const Text('🏃', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Text(
              'No exercise logged today\nTap a workout below to get started',
              style: AppTypography.bodyMd
                  .copyWith(color: AppColors.neutral500),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Activity log card (horizontal scroll) ────────────────────────────────────

class _ActivityLogCard extends StatelessWidget {
  final ExerciseLog log;
  const _ActivityLogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.saffron50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.saffron100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(log.exerciseEmoji,
                  style: const TextStyle(fontSize: 22)),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.saffron500,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${log.caloriesBurned} kcal',
                  style: AppTypography.labelSm.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                log.exerciseName,
                style: AppTypography.labelMd
                    .copyWith(color: AppColors.neutral900),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${log.durationMin} min',
                style: AppTypography.bodySm
                    .copyWith(color: AppColors.neutral500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Exercise card (grid) ──────────────────────────────────────────────────────

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseCard({required this.exercise, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.neutral100),
          boxShadow: [
            BoxShadow(
              color: AppColors.neutral900.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(exercise.emoji,
                    style: const TextStyle(fontSize: 28)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.neutral100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'MET ${exercise.met.toStringAsFixed(1)}',
                    style: AppTypography.labelSm
                        .copyWith(color: AppColors.neutral500),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTypography.labelMd
                      .copyWith(color: AppColors.neutral900),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  exercise.description,
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.neutral400),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Duration picker bottom sheet ──────────────────────────────────────────────

class _DurationPickerSheet extends ConsumerStatefulWidget {
  final Exercise exercise;
  const _DurationPickerSheet({required this.exercise});

  @override
  ConsumerState<_DurationPickerSheet> createState() =>
      _DurationPickerSheetState();
}

class _DurationPickerSheetState
    extends ConsumerState<_DurationPickerSheet> {
  double _durationMin = 30;
  bool _isLogging = false;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final weightKg =
        profileAsync.value?.currentWeightKg ?? 70.0;
    final calories = widget.exercise.calculateCalories(
      weightKg: weightKg,
      durationMin: _durationMin.toInt(),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Exercise header
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.saffron50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.saffron100),
                ),
                child: Center(
                  child: Text(widget.exercise.emoji,
                      style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.exercise.name,
                      style: AppTypography.headingMd),
                  Text(
                    widget.exercise.description,
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral500),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Duration value display (saffron bubble style from onboarding)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.saffron50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.saffron100),
            ),
            child: Center(
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${_durationMin.toInt()}',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: AppColors.saffron500,
                            height: 1,
                          ),
                        ),
                        TextSpan(
                          text: '  min',
                          style: AppTypography.bodyLg.copyWith(
                            color: AppColors.neutral500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '~$calories kcal burned',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.saffron600,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Based on ${weightKg.toStringAsFixed(0)}kg body weight',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral400),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Duration slider (5-120 min, step 5)
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: AppColors.saffron500,
              inactiveTrackColor: AppColors.neutral100,
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 13,
                elevation: 4,
                pressedElevation: 8,
              ),
              overlayColor:
                  AppColors.saffron500.withValues(alpha: 0.12),
              overlayShape:
                  const RoundSliderOverlayShape(overlayRadius: 24),
              valueIndicatorColor: AppColors.saffron500,
              valueIndicatorShape:
                  const PaddleSliderValueIndicatorShape(),
              showValueIndicator:
                  ShowValueIndicator.onlyForDiscrete,
              valueIndicatorTextStyle:
                  AppTypography.labelMd.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Slider(
              value: _durationMin,
              min: 5,
              max: 120,
              divisions: 23, // (120-5)/5 = 23 steps
              label: '${_durationMin.toInt()} min',
              onChanged: (v) {
                HapticFeedback.selectionClick();
                final stepped = (v / 5).roundToDouble() * 5;
                setState(() =>
                    _durationMin = stepped.clamp(5, 120));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('5 min',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral400)),
                Text('120 min',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral400)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Log button
          ThaliButton(
            label: 'Log Exercise',
            isLoading: _isLogging,
            onTap: _logExercise,
          ),
        ],
      ),
    );
  }

  Future<void> _logExercise() async {
    setState(() => _isLogging = true);
    try {
      await ref.read(exerciseActionsProvider).logExercise(
            widget.exercise.name,
            _durationMin.toInt(),
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(widget.exercise.emoji,
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${widget.exercise.name} logged — ${_durationMin.toInt()} min',
                    style: AppTypography.bodyMd
                        .copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.leaf500,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to log exercise: ${e.toString()}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLogging = false);
    }
  }
}
