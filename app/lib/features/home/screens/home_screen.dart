import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/theme/animations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/calorie_ring.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/animated_counter.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final summaryAsync = ref.watch(dailySummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.surface0,
      body: Stack(
        children: [
          // ── Background gradient mesh ──
          Positioned(
            top: -80,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.neon500.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 200,
            right: -120,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.electric500.withValues(alpha: 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Main content ──
          RefreshIndicator(
            color: AppColors.neon500,
            backgroundColor: AppColors.surface100,
            onRefresh: () async {
              ref.invalidate(dailySummaryProvider);
              await ref.read(dailySummaryProvider.future);
            },
            child: CustomScrollView(
              slivers: [
                // ── App Bar ──
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  pinned: true,
                  elevation: 0,
                  expandedHeight: 0,
                  titleSpacing: 0,
                  title: profileAsync.when(
                    data: (profile) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greeting(),
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                                Text(
                                  profile?.firstName ?? 'there',
                                  style: AppTypography.headingLg.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Streak badge (dark version)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.neon500.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.neon500.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 14)),
                                const SizedBox(width: 4),
                                Text(
                                  '0 day streak',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.neon500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ),

                // ── Hero: Calorie Ring + Macro Rings ──
                SliverToBoxAdapter(
                  child: summaryAsync.when(
                    data: (summary) => profileAsync.when(
                      data: (profile) => _HeroSection(
                        summary: summary,
                        calorieTarget: profile?.targets?.calories ?? 1800,
                        proteinTarget: profile?.targets?.proteinG ?? 80,
                        carbsTarget: profile?.targets?.carbsG ?? 220,
                        fatTarget: profile?.targets?.fatG ?? 55,
                        fiberTarget: profile?.targets?.fiberG ?? 30,
                      ),
                      loading: () => _HeroSection(
                        summary: summary,
                        calorieTarget: 1800,
                        proteinTarget: 80,
                        carbsTarget: 220,
                        fatTarget: 55,
                        fiberTarget: 30,
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    loading: () => const _CalorieShimmer(),
                    error: (_, __) => const _ErrorBanner(message: 'Could not load today\'s data'),
                  ),
                ),

                // ── Water + Steps Glass Cards ──
                SliverToBoxAdapter(
                  child: summaryAsync.when(
                    data: (summary) => profileAsync.when(
                      data: (profile) => _QuickStats(
                        waterMl: summary.waterMl,
                        waterTarget: profile?.targets?.waterMl ?? 2500,
                        steps: summary.steps,
                      ),
                      loading: () => _QuickStats(waterMl: 0, waterTarget: 2500, steps: 0),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    loading: () => const SizedBox(height: 80),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ),

                // ── Daily Insight ──
                SliverToBoxAdapter(
                  child: profileAsync.when(
                    data: (profile) => _InsightCard(
                      caloriesConsumed: summaryAsync.valueOrNull?.totalCalories ?? 0,
                      calorieTarget: profile?.targets?.calories ?? 1800,
                      goal: profile?.goal ?? 'maintain',
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ),

                // ── Quick Actions (categorized horizontal scroll) ──
                const SliverToBoxAdapter(child: _QuickActions()),

                // ── Today's Meals ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Text("Today's meals",
                      style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ),

                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final meal = AppConstants.mealTypes[i];
                      return summaryAsync.when(
                        data: (summary) => _MealSection(
                          meal: meal,
                          entries: summary.entriesForMeal(meal.id),
                        ),
                        loading: () => _MealSection(meal: meal, entries: const []),
                        error: (_, __) => _MealSection(meal: meal, entries: const []),
                      );
                    },
                    childCount: AppConstants.mealTypes.length,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _LogFab(),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ── Hero Section: Calorie Ring + 4 Macro Rings ──────────────────────────────

class _HeroSection extends StatelessWidget {
  final DailySummary summary;
  final int calorieTarget;
  final int proteinTarget;
  final int carbsTarget;
  final int fatTarget;
  final int fiberTarget;

  const _HeroSection({
    required this.summary,
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbsTarget,
    required this.fatTarget,
    required this.fiberTarget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        children: [
          // Hero calorie ring
          CalorieRing(
            consumed: summary.totalCalories,
            target: calorieTarget,
            size: 210,
          ),
          const SizedBox(height: 24),
          // 4 macro progress rings in a row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _MacroRing(
                label: 'Protein',
                current: summary.totalProteinG.round(),
                target: proteinTarget,
                gradient: AppColors.proteinGradient,
              ),
              _MacroRing(
                label: 'Carbs',
                current: summary.totalCarbsG.round(),
                target: carbsTarget,
                gradient: AppColors.carbGradient,
              ),
              _MacroRing(
                label: 'Fat',
                current: summary.totalFatG.round(),
                target: fatTarget,
                gradient: AppColors.fatGradient,
              ),
              _MacroRing(
                label: 'Fiber',
                current: summary.totalFiberG.round(),
                target: fiberTarget,
                gradient: AppColors.fiberGradient,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroRing extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Gradient gradient;

  const _MacroRing({
    required this.label,
    required this.current,
    required this.target,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? current / target : 0.0;
    return Column(
      children: [
        ProgressRing(
          progress: progress,
          size: 58,
          strokeWidth: 5,
          gradient: gradient,
          value: '${current}g',
          label: null,
          showLabel: true,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.textTertiary,
            fontSize: 11,
          ),
        ),
        Text(
          '${(progress * 100).round()}%',
          style: AppTypography.labelSm.copyWith(
            color: progress >= 1.0 ? AppColors.neon500 : AppColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ── Quick Stats (Water + Steps) Glass Cards ──────────────────────────────────

class _QuickStats extends StatelessWidget {
  final int waterMl;
  final int waterTarget;
  final int steps;

  const _QuickStats({required this.waterMl, required this.waterTarget, required this.steps});

  @override
  Widget build(BuildContext context) {
    final waterProgress = waterTarget > 0 ? (waterMl / waterTarget).clamp(0.0, 1.0) : 0.0;
    final waterL = (waterMl / 1000).toStringAsFixed(1);
    final waterTargetL = (waterTarget / 1000).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        children: [
          // Water card
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              onTap: () => context.go(AppRoutes.water),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('💧', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text('Water',
                        style: AppTypography.labelMd.copyWith(color: AppColors.electric500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Animated progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: waterProgress),
                      duration: AppAnimations.ring,
                      curve: Curves.easeOutCubic,
                      builder: (_, value, __) => LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: AppColors.surface300,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electric500),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${waterL}L / ${waterTargetL}L',
                    style: AppTypography.labelSm.copyWith(color: AppColors.electric400),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Steps card
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('👣', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text('Steps',
                        style: AppTypography.labelMd.copyWith(color: AppColors.leaf500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: (steps / AppConstants.defaultDailyStepGoal).clamp(0.0, 1.0)),
                      duration: AppAnimations.ring,
                      curve: Curves.easeOutCubic,
                      builder: (_, value, __) => LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: AppColors.surface300,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.leaf500),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      AnimatedCounter.integer(
                        value: steps,
                        style: AppTypography.labelSm.copyWith(color: AppColors.leaf400),
                      ),
                      Text(
                        ' / ${_formatSteps(AppConstants.defaultDailyStepGoal)}',
                        style: AppTypography.labelSm.copyWith(color: AppColors.leaf400),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatSteps(int steps) {
    if (steps >= 1000) return '${(steps / 1000).toStringAsFixed(1)}k';
    return '$steps';
  }
}

// ── Daily Insight Card (dark glass) ──────────────────────────────────────────

class _InsightCard extends StatelessWidget {
  final int caloriesConsumed;
  final int calorieTarget;
  final String goal;

  const _InsightCard({
    required this.caloriesConsumed,
    required this.calorieTarget,
    required this.goal,
  });

  static const _tips = [
    ('🌿', 'Dal is one of the best plant proteins — 1 katori provides ~9g protein at only 120 kcal.'),
    ('🫓', 'A single roti (30g) has ~80 kcal. Swap maida roti for multigrain to triple the fiber.'),
    ('🧆', 'Rajma + rice is a complete protein — the amino acids complement each other perfectly.'),
    ('🥛', 'A glass of chaas (buttermilk) has only 40 kcal but keeps you full for 2+ hours.'),
    ('🌶️', 'Turmeric (haldi) contains curcumin — anti-inflammatory and supports fat metabolism.'),
    ('🍚', 'Cooling cooked rice increases resistant starch, cutting its glycemic impact by ~30%.'),
    ('🥗', 'Eating your sabzi before your roti slows glucose absorption and reduces post-meal spikes.'),
    ('☀️', 'Most Indians are Vitamin D deficient. 15 min of morning sun covers your daily needs.'),
  ];

  @override
  Widget build(BuildContext context) {
    final idx = DateTime.now().dayOfYear % _tips.length;
    final (emoji, tip) = _tips[idx];

    String headline;
    Color accentColor;
    if (caloriesConsumed == 0) {
      headline = 'Start logging your meals today!';
      accentColor = AppColors.neon500;
    } else {
      final remaining = calorieTarget - caloriesConsumed;
      if (remaining > 0) {
        headline = '$remaining kcal remaining today';
        accentColor = AppColors.neon500;
      } else {
        headline = 'You\'ve hit your calorie goal!';
        accentColor = AppColors.electric500;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GlassCard(
        glow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    headline,
                    style: AppTypography.labelMd.copyWith(color: accentColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: AppColors.surface300),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tip,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension on DateTime {
  int get dayOfYear {
    return difference(DateTime(year, 1, 1)).inDays;
  }
}

// ── Quick Actions (categorized horizontal scroll) ────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    const categories = [
      _ActionCategory('Top Features', [
        _ActionItem('🤖', 'Coach',       AppRoutes.coach),
        _ActionItem('📸', 'Body Scan',   AppRoutes.bodyScan),
        _ActionItem('🏋️', 'Gym Scan',    AppRoutes.gymScanner),
        _ActionItem('📖', 'Recipes',     AppRoutes.recipes),
        _ActionItem('🧘', 'Wellness',    AppRoutes.wellness),
      ]),
      _ActionCategory('Track', [
        _ActionItem('🏃', 'Exercise',    AppRoutes.exercise),
        _ActionItem('🌙', 'Fasting',     AppRoutes.fasting),
        _ActionItem('🫒', 'Oil Track',   AppRoutes.oilTracker),
        _ActionItem('☕', 'Chai Calc',   AppRoutes.chaiCalculator),
        _ActionItem('🎤', 'Voice Log',   AppRoutes.voiceLog),
        _ActionItem('🏷️', 'Scan Food',   AppRoutes.barcodeScanner),
      ]),
      _ActionCategory('Analyze', [
        _ActionItem('🔬', 'Lab Report',  AppRoutes.labReports),
        _ActionItem('🩸', 'Glucose',     AppRoutes.cgm),
        _ActionItem('📐', 'Measure',     AppRoutes.measurements),
        _ActionItem('⌚', 'Activity',    AppRoutes.wearables),
      ]),
      _ActionCategory('Social', [
        _ActionItem('👨‍👩‍👧', 'Family',      AppRoutes.family),
        _ActionItem('🌍', 'Community',   AppRoutes.communityRecipes),
        _ActionItem('🪔', 'Festivals',   AppRoutes.festivals),
        _ActionItem('👨‍⚕️', 'Dietitian',   AppRoutes.marketplace),
      ]),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Quick Actions',
              style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 12),
          for (final cat in categories) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                cat.title,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textTertiary,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: cat.items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final item = cat.items[i];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.push(item.route);
                    },
                    child: Container(
                      width: 72,
                      decoration: BoxDecoration(
                        color: AppColors.surface100,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.surface300,
                          width: 0.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(item.emoji, style: const TextStyle(fontSize: 24)),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionCategory {
  final String title;
  final List<_ActionItem> items;
  const _ActionCategory(this.title, this.items);
}

class _ActionItem {
  final String emoji;
  final String label;
  final String route;
  const _ActionItem(this.emoji, this.label, this.route);
}

// ── Meal Section (dark cards with left color stripe) ─────────────────────────

class _MealSection extends StatefulWidget {
  final MealType meal;
  final List<MealLogEntry> entries;

  const _MealSection({required this.meal, required this.entries});

  @override
  State<_MealSection> createState() => _MealSectionState();
}

class _MealSectionState extends State<_MealSection> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.entries.isNotEmpty;
  }

  int get _totalCalories => widget.entries.fold(0, (s, e) => s + e.calories);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surface300, width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left color stripe
            Container(
              width: 4,
              constraints: const BoxConstraints(minHeight: 56),
              decoration: BoxDecoration(
                color: _mealColor(widget.meal.id),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            // Content
            Expanded(
              child: Column(
                children: [
                  // Header
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _expanded = !_expanded);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Text(widget.meal.emoji, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.meal.label,
                                  style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary),
                                ),
                                Text(
                                  widget.meal.defaultTime,
                                  style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          ),
                          if (_totalCalories > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.neon500.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: AnimatedCounter.integer(
                                value: _totalCalories,
                                style: AppTypography.labelSm.copyWith(color: AppColors.neon500),
                                suffix: ' kcal',
                              ),
                            ),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textTertiary, size: 22),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Entries
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 250),
                    firstCurve: Curves.easeOut,
                    secondCurve: Curves.easeIn,
                    crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: Column(
                      children: [
                        Divider(height: 1, color: AppColors.surface300),
                        if (widget.entries.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(Icons.add_circle_outline,
                                  color: AppColors.textTertiary, size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  'Nothing logged yet',
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          )
                        else
                          for (final entry in widget.entries) _FoodEntry(entry: entry),
                        // Add button
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.foodSearch, extra: widget.meal.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                Icon(Icons.add_rounded, color: AppColors.neon500, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Add food',
                                  style: AppTypography.labelMd.copyWith(color: AppColors.neon500),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _mealColor(String mealId) {
    return switch (mealId) {
      'breakfast'    => AppColors.saffron500,
      'lunch'        => AppColors.leaf500,
      'snack'        => AppColors.turmeric500,
      'high_tea'     => AppColors.electric500,
      'dinner'       => AppColors.neon500,
      'post_dinner'  => AppColors.textTertiary,
      _              => AppColors.neon500,
    };
  }
}

class _FoodEntry extends StatelessWidget {
  final MealLogEntry entry;
  const _FoodEntry({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Row(
        children: [
          if (entry.photoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                entry.photoUrl!,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(width: 40, height: 40),
              ),
            )
          else
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.restaurant_outlined, color: AppColors.textTertiary, size: 20),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.foodName,
                  style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${entry.quantity.toStringAsFixed(entry.quantity % 1 == 0 ? 0 : 1)} ${entry.unit}',
                  style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          Text(
            '${entry.calories} kcal',
            style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Log FAB (neon gradient glow) ─────────────────────────────────────────────

class _LogFab extends StatefulWidget {
  @override
  State<_LogFab> createState() => _LogFabState();
}

class _LogFabState extends State<_LogFab> with SingleTickerProviderStateMixin {
  bool _open = false;
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppAnimations.normal);
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    setState(() {
      _open = !_open;
      _open ? _ctrl.forward() : _ctrl.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Mini FABs
        ScaleTransition(
          scale: _scale,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _MiniFab(
                icon: Icons.photo_camera_outlined,
                label: 'Scan food',
                onTap: () {
                  _toggle();
                  context.go(AppRoutes.mealLog);
                },
              ),
              const SizedBox(height: 8),
              _MiniFab(
                icon: Icons.search_rounded,
                label: 'Search food',
                onTap: () {
                  _toggle();
                  context.go(AppRoutes.foodSearch, extra: 'lunch');
                },
              ),
              const SizedBox(height: 8),
              _MiniFab(
                icon: Icons.water_drop_outlined,
                label: 'Log water',
                onTap: () {
                  _toggle();
                  context.go(AppRoutes.water);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        // Main FAB — neon gradient
        GestureDetector(
          onTap: _toggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: _open ? null : AppColors.neonGradient,
              color: _open ? AppColors.surface300 : null,
              shape: BoxShape.circle,
              boxShadow: _open
                  ? null
                  : AppColors.neonGlow(opacity: 0.4, blur: 16),
            ),
            child: AnimatedRotation(
              turns: _open ? 0.125 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.add_rounded,
                color: _open ? AppColors.textPrimary : AppColors.surface0,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniFab extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MiniFab({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface200,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(label,
              style: AppTypography.labelSm.copyWith(color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface200,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.neon500, size: 20),
          ),
        ],
      ),
    );
  }
}

// ── Shimmer / Error placeholders ─────────────────────────────────────────────

class _CalorieShimmer extends StatelessWidget {
  const _CalorieShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: AppColors.surface200,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (_) => Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.surface200,
                  shape: BoxShape.circle,
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error500.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error500.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.error500, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
              style: AppTypography.bodyMd.copyWith(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }
}
