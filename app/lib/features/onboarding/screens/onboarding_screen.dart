import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/thali_button.dart';
import '../providers/onboarding_provider.dart';
import '../../profile/screens/health_conditions_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _onNext() async {
    final notifier = ref.read(onboardingProvider.notifier);
    final state = ref.read(onboardingProvider);
    // Now 5 steps: 0–4
    if (state.currentStep < 4) {
      notifier.nextStep();
      _goToStep(state.currentStep + 1);
    } else {
      // Final step — submit
      final success = await notifier.submit();
      if (success && mounted) {
        context.go(AppRoutes.planSummary);
      }
    }
  }

  void _onBack() {
    final state = ref.read(onboardingProvider);
    if (state.currentStep == 0) {
      context.go(AppRoutes.login);
    } else {
      ref.read(onboardingProvider.notifier).prevStep();
      _goToStep(state.currentStep - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    color: AppColors.neutral700,
                    onPressed: _onBack,
                  ),
                  Expanded(
                    child: _StepIndicator(
                      totalSteps: 5,
                      currentStep: state.currentStep,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _Step1AboutYou(),
                  _Step2BodyMetrics(),
                  _Step3Goals(),
                  _Step4Diet(),
                  _Step5HealthConditions(),
                ],
              ),
            ),
            // Error message
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Text(
                  state.errorMessage!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.error500),
                  textAlign: TextAlign.center,
                ),
              ),
            // Next button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ThaliButton(
                label: state.currentStep == 4 ? 'See My Plan ✨' : 'Continue',
                onTap: state.isCurrentStepValid ? _onNext : null,
                isLoading: state.isSubmitting,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step Indicator ─────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;
  const _StepIndicator({required this.totalSteps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final isActive = i <= currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: isActive ? AppColors.saffron500 : AppColors.neutral100,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

// ── Step 1: About You ──────────────────────────────────────────────────────────

class _Step1AboutYou extends ConsumerStatefulWidget {
  const _Step1AboutYou();

  @override
  ConsumerState<_Step1AboutYou> createState() => _Step1AboutYouState();
}

class _Step1AboutYouState extends ConsumerState<_Step1AboutYou> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    final state = ref.read(onboardingProvider);
    _nameCtrl = TextEditingController(text: state.fullName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tell us about yourself', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'Help us personalize your nutrition plan',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 40),

          // Full name
          _FieldLabel('Your name'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (v) => notifier.update((s) => s.copyWith(fullName: v)),
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral900),
            decoration: _inputDecoration('e.g. Priya Sharma'),
          ),

          const SizedBox(height: 28),

          // Age
          _FieldLabel('Your age'),
          const SizedBox(height: 8),
          _ValueSlider(
            value: state.age.toDouble(),
            min: 12,
            max: 80,
            unit: 'years',
            onChanged: (v) => notifier.update((s) => s.copyWith(age: v.toInt())),
          ),

          const SizedBox(height: 28),

          // Gender
          _FieldLabel('Gender'),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final g in [
                ('male', 'Male', '👨'),
                ('female', 'Female', '👩'),
                ('other', 'Other', '🧑'),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _SelectChip(
                      label: g.$2,
                      emoji: g.$3,
                      isSelected: state.gender == g.$1,
                      onTap: () => notifier.update((s) => s.copyWith(gender: g.$1)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Step 2: Body Metrics ───────────────────────────────────────────────────────

class _Step2BodyMetrics extends ConsumerWidget {
  const _Step2BodyMetrics();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your body metrics', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'Used to calculate your daily calorie needs',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 40),

          _FieldLabel('Height'),
          const SizedBox(height: 8),
          _ValueSlider(
            value: state.heightCm,
            min: 100,
            max: 250,
            step: 1,
            unit: 'cm',
            onChanged: (v) => notifier.update((s) => s.copyWith(heightCm: v)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Average Indian adult: 165 cm (women), 171 cm (men)',
              style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
            ),
          ),

          const SizedBox(height: 28),

          _FieldLabel('Current weight'),
          const SizedBox(height: 8),
          _ValueSlider(
            value: state.currentWeightKg,
            min: 30,
            max: 200,
            step: 0.5,
            unit: 'kg',
            onChanged: (v) => notifier.update((s) => s.copyWith(currentWeightKg: v)),
          ),

          const SizedBox(height: 28),

          _FieldLabel('Target weight ${state.goal == "maintain" ? "(optional)" : ""}'),
          const SizedBox(height: 8),
          _ValueSlider(
            value: state.targetWeightKg ?? state.currentWeightKg,
            min: 30,
            max: 200,
            step: 0.5,
            unit: 'kg',
            onChanged: (v) => notifier.update((s) => s.copyWith(targetWeightKg: v)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Safe rate: 0.5–1 kg/week (500–1000 kcal/day deficit)',
              style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Step 3: Goals ──────────────────────────────────────────────────────────────

class _Step3Goals extends ConsumerWidget {
  const _Step3Goals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What's your goal?", style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'We\'ll build your meal plan around this',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 32),

          // Goal cards
          for (final goal in AppConstants.goals)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GoalCard(
                goal: goal,
                isSelected: state.goal == goal.id,
                onTap: () => notifier.update((s) => s.copyWith(goal: goal.id)),
              ),
            ),

          const SizedBox(height: 24),
          _FieldLabel('Activity level'),
          const SizedBox(height: 12),

          // Activity level
          for (final level in AppConstants.activityLevels)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ActivityRow(
                level: level,
                isSelected: state.activityLevel == level.id,
                onTap: () => notifier.update((s) => s.copyWith(activityLevel: level.id)),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Step 4: Diet ───────────────────────────────────────────────────────────────

class _Step4Diet extends ConsumerWidget {
  const _Step4Diet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your diet preferences', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'We\'ll suggest meals you\'ll actually enjoy',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 32),

          _FieldLabel('Diet type'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final diet in AppConstants.dietPreferences)
                _SelectChip(
                  label: diet.label,
                  emoji: diet.emoji,
                  isSelected: state.dietPreference == diet.id,
                  onTap: () => notifier.update((s) => s.copyWith(dietPreference: diet.id)),
                ),
            ],
          ),

          const SizedBox(height: 28),
          _FieldLabel('Your region'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final region in AppConstants.regions)
                _SelectChip(
                  label: '${region.flag} ${region.label}',
                  emoji: '',
                  isSelected: state.region == region.id,
                  onTap: () => notifier.update((s) => s.copyWith(region: region.id)),
                ),
            ],
          ),

          const SizedBox(height: 28),
          _FieldLabel('Medical conditions (if any)'),
          const SizedBox(height: 4),
          Text(
            'Helps us give safer meal recommendations',
            style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final condition in AppConstants.medicalConditions)
                _SelectChip(
                  label: condition,
                  emoji: '',
                  isSelected: state.medicalConditions.contains(condition),
                  onTap: () {
                    final current = List<String>.from(state.medicalConditions);
                    if (current.contains(condition)) {
                      current.remove(condition);
                    } else {
                      if (condition == 'None') {
                        current.clear();
                      } else {
                        current.remove('None');
                      }
                      current.add(condition);
                    }
                    notifier.update((s) => s.copyWith(medicalConditions: current));
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Shared Sub-widgets ─────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: AppTypography.labelMd.copyWith(color: AppColors.neutral700),
      );
}

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.neutral300),
  filled: true,
  fillColor: AppColors.neutral50,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.neutral100),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.neutral100),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.saffron500, width: 2),
  ),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
);

class _ValueSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final double step;
  final String unit;
  final ValueChanged<double> onChanged;

  const _ValueSlider({
    required this.value,
    required this.min,
    required this.max,
    this.step = 1.0,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final display = value == value.truncateToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Value bubble
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.saffron50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.saffron100),
          ),
          child: Center(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: display,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: AppColors.saffron500,
                      height: 1,
                    ),
                  ),
                  TextSpan(
                    text: '  $unit',
                    style: AppTypography.bodyLg.copyWith(
                      color: AppColors.neutral500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Slider track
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
            overlayColor: AppColors.saffron500.withValues(alpha: 0.12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            valueIndicatorColor: AppColors.saffron500,
            valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
            showValueIndicator: ShowValueIndicator.onlyForDiscrete,
            valueIndicatorTextStyle: AppTypography.labelMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            label: '$display $unit',
            onChanged: (v) {
              HapticFeedback.selectionClick();
              final stepped = (v / step).roundToDouble() * step;
              onChanged(stepped.clamp(min, max));
            },
          ),
        ),
        // Min / max range labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                step < 1.0 ? '${min.toStringAsFixed(1)} $unit' : '${min.toInt()} $unit',
                style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
              ),
              Text(
                step < 1.0 ? '${max.toStringAsFixed(1)} $unit' : '${max.toInt()} $unit',
                style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffron500.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.saffron500 : AppColors.neutral200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          emoji.isEmpty ? label : '$emoji $label',
          style: AppTypography.labelMd.copyWith(
            color: isSelected ? AppColors.saffron600 : AppColors.neutral700,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({required this.goal, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffron500.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.saffron500 : AppColors.neutral100,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(goal.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(goal.label, style: AppTypography.labelLg.copyWith(color: AppColors.neutral900)),
                  const SizedBox(height: 2),
                  Text(
                    goal.description,
                    style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.saffron500 : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.saffron500 : AppColors.neutral200,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final ActivityLevel level;
  final bool isSelected;
  final VoidCallback onTap;

  const _ActivityRow({required this.level, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffron500.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.saffron500 : AppColors.neutral100,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(level.icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(level.label, style: AppTypography.labelMd.copyWith(color: AppColors.neutral900)),
                  Text(level.description, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.saffron500, size: 22),
          ],
        ),
      ),
    );
  }
}

// ── Step 5: Health Conditions ──────────────────────────────────────────────────

class _Step5HealthConditions extends ConsumerWidget {
  const _Step5HealthConditions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Any health conditions?', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            "We'll personalize your plan",
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 28),

          HealthConditionsSelector(
            selected: state.healthConditions,
            onChanged: (updated) {
              notifier.update((s) => s.copyWith(healthConditions: updated));
            },
          ),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.info100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.info500.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ℹ️', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'For personalization only. Always consult your doctor for medical advice.',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.info500),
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
