import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

// ── Model ──────────────────────────────────────────────────────────────────────

class _WeightEntry {
  final double weight;
  final DateTime date;
  const _WeightEntry({required this.weight, required this.date});
}

// ── Providers ──────────────────────────────────────────────────────────────────

final weightLogsProvider = FutureProvider<List<_WeightEntry>>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return [];
  final supabase = ref.watch(supabaseProvider);
  try {
    final results = await supabase
        .from('weight_logs')
        .select('weight_kg, logged_at')
        .eq('user_id', authUser.id)
        .order('logged_at', ascending: true)
        .limit(30);
    return (results as List).map((r) => _WeightEntry(
          weight: (r['weight_kg'] as num).toDouble(),
          date: DateTime.parse(r['logged_at'] as String).toLocal(),
        )).toList();
  } catch (_) {
    return [];
  }
});

// ── Screen ─────────────────────────────────────────────────────────────────────

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final logsAsync = ref.watch(weightLogsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Progress', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: profileAsync.when(
        data: (profile) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats grid
              Row(
                children: [
                  _StatCard(
                    label: 'Current Weight',
                    value: '${profile?.currentWeightKg.toStringAsFixed(1) ?? "--"}kg',
                    icon: '⚖️',
                    color: AppColors.saffron50,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    label: 'Target Weight',
                    value: '${profile?.targetWeightKg?.toStringAsFixed(1) ?? "--"}kg',
                    icon: '🎯',
                    color: AppColors.leaf50,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _StatCard(
                    label: 'BMI',
                    value: profile != null ? profile.bmi.toStringAsFixed(1) : '--',
                    icon: '📊',
                    sublabel: profile?.bmiCategory,
                    color: const Color(0xFFEFF6FF),
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    label: 'Est. Timeline',
                    value: profile != null && profile.estimatedWeeksToGoal < 200
                        ? '${profile.estimatedWeeksToGoal}w'
                        : '--',
                    icon: '📅',
                    color: const Color(0xFFFFFBEB),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Weight chart section
              Text('Weight History', style: AppTypography.headingMd),
              const SizedBox(height: 16),

              logsAsync.when(
                data: (logs) => logs.isEmpty
                    ? _EmptyChart(
                        currentWeight: profile?.currentWeightKg ?? 70,
                        targetWeight: profile?.targetWeightKg,
                        onLog: () => _showLogWeightModal(
                          context,
                          ref,
                          profile?.currentWeightKg ?? 70,
                        ),
                      )
                    : Column(
                        children: [
                          _WeightChartWidget(
                            entries: logs,
                            targetWeight: profile?.targetWeightKg,
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                loading: () => const _ChartSkeleton(),
                error: (_, __) => const _ChartSkeleton(),
              ),

              const SizedBox(height: 4),

              // Log weight button
              GestureDetector(
                onTap: () => _showLogWeightModal(
                  context,
                  ref,
                  profile?.currentWeightKg ?? 70,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.saffron50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.saffron100),
                  ),
                  child: Row(
                    children: [
                      const Text('⚖️', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Log today\'s weight', style: AppTypography.labelMd),
                            Text(
                              'Weigh yourself first thing in the morning',
                              style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.add_circle_rounded,
                          color: AppColors.saffron500, size: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.saffron500)),
        error: (_, __) => Center(
            child: Text('Could not load profile', style: AppTypography.bodyMd)),
      ),
    );
  }

  void _showLogWeightModal(
      BuildContext context, WidgetRef ref, double currentWeight) {
    double tempWeight = currentWeight;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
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
              Text('Log Today\'s Weight', style: AppTypography.headingMd),
              const SizedBox(height: 6),
              Text(
                'Best logged first thing in the morning',
                style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
              ),
              const SizedBox(height: 24),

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
                          text: tempWeight.toStringAsFixed(1),
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: AppColors.saffron500,
                            height: 1,
                          ),
                        ),
                        TextSpan(
                          text: '  kg',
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

              // Slider
              SliderTheme(
                data: SliderTheme.of(ctx).copyWith(
                  trackHeight: 6,
                  activeTrackColor: AppColors.saffron500,
                  inactiveTrackColor: AppColors.neutral100,
                  thumbColor: Colors.white,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 13,
                    elevation: 4,
                  ),
                  overlayColor: AppColors.saffron500.withValues(alpha: 0.12),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                ),
                child: Slider(
                  value: tempWeight.clamp(30.0, 200.0),
                  min: 30,
                  max: 200,
                  divisions: 340,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setSheetState(
                        () => tempWeight = (v * 2).round() / 2); // 0.5 steps
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('30 kg',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.neutral400)),
                    Text('200 kg',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.neutral400)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    await _saveWeight(ctx, ref, tempWeight);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.saffron500,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999)),
                  ),
                  child:
                      Text('Save Weight', style: AppTypography.labelLg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveWeight(
      BuildContext context, WidgetRef ref, double weight) async {
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;
    final supabase = ref.read(supabaseProvider);

    try {
      await Future.wait([
        // Log entry
        supabase.from('weight_logs').insert({
          'user_id': authUser.id,
          'weight_kg': weight,
          'logged_at': DateTime.now().toUtc().toIso8601String(),
        }),
        // Update profile current weight
        supabase
            .from('users')
            .update({'current_weight_kg': weight}).eq('id', authUser.id),
      ]);
      ref.invalidate(weightLogsProvider);
      ref.invalidate(userProfileProvider);
    } catch (_) {
      // weight_logs table may not exist yet; still update profile
      await supabase
          .from('users')
          .update({'current_weight_kg': weight}).eq('id', authUser.id);
      ref.invalidate(userProfileProvider);
    }

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Weight logged: ${weight.toStringAsFixed(1)} kg'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
    }
  }
}

// ── Weight Chart ──────────────────────────────────────────────────────────────

class _WeightChartWidget extends StatelessWidget {
  final List<_WeightEntry> entries;
  final double? targetWeight;

  const _WeightChartWidget({required this.entries, this.targetWeight});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220,
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOut,
        builder: (_, progress, __) => CustomPaint(
          painter: _WeightChartPainter(
            entries: entries,
            targetWeight: targetWeight,
            progress: progress,
          ),
        ),
      ),
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final List<_WeightEntry> entries;
  final double? targetWeight;
  final double progress;

  _WeightChartPainter({
    required this.entries,
    required this.targetWeight,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;

    final weights = entries.map((e) => e.weight).toList();
    final allWeights = [...weights, if (targetWeight != null) targetWeight!];
    final minW = allWeights.reduce(math.min) - 1.5;
    final maxW = allWeights.reduce(math.max) + 1.5;
    final range = (maxW - minW).clamp(1.0, double.infinity);

    final padL = 44.0;
    const padR = 16.0;
    const padT = 8.0;
    const padB = 28.0;

    final chartW = size.width - padL - padR;
    final chartH = size.height - padT - padB;

    double xFor(int i) => padL + (i / (entries.length - 1).clamp(1, 999)) * chartW;
    double yFor(double w) =>
        padT + (1 - (w - minW) / range) * chartH;

    // Grid lines + Y labels
    final gridPaint = Paint()
      ..color = AppColors.neutral200
      ..strokeWidth = 1;
    final labelStyle = TextStyle(
      fontSize: 10,
      color: AppColors.neutral400,
      fontFamily: 'PlusJakartaSans',
    );
    for (int i = 0; i <= 4; i++) {
      final w = minW + (range * i / 4);
      final y = yFor(w);
      canvas.drawLine(Offset(padL, y), Offset(size.width - padR, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(text: w.toStringAsFixed(1), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // Target weight dashed line
    if (targetWeight != null) {
      final ty = yFor(targetWeight!);
      final dashPaint = Paint()
        ..color = AppColors.leaf400.withValues(alpha: 0.7)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      double x = padL;
      const dashLen = 6.0, gapLen = 4.0;
      while (x < size.width - padR) {
        canvas.drawLine(
          Offset(x, ty),
          Offset(math.min(x + dashLen, size.width - padR), ty),
          dashPaint,
        );
        x += dashLen + gapLen;
      }
      final tp = TextPainter(
        text: TextSpan(
          text: '  Target',
          style: labelStyle.copyWith(color: AppColors.leaf500),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(padL + 4, ty - tp.height - 2));
    }

    // Line path (animated)
    final visibleCount = math.max(2, (entries.length * progress).ceil());
    final visibleEntries = entries.sublist(0, visibleCount.clamp(0, entries.length));

    if (visibleEntries.length < 2) {
      // Just draw a dot
      canvas.drawCircle(
        Offset(xFor(0), yFor(visibleEntries[0].weight)),
        5,
        Paint()..color = AppColors.saffron500,
      );
      return;
    }

    // Gradient fill under curve
    final fillPath = Path();
    fillPath.moveTo(xFor(0), yFor(visibleEntries[0].weight));
    for (int i = 1; i < visibleEntries.length; i++) {
      fillPath.lineTo(xFor(i), yFor(visibleEntries[i].weight));
    }
    fillPath.lineTo(xFor(visibleEntries.length - 1), padT + chartH);
    fillPath.lineTo(xFor(0), padT + chartH);
    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppColors.saffron400.withValues(alpha: 0.25),
            AppColors.saffron400.withValues(alpha: 0.02),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, padT, size.width, chartH)),
    );

    // Line
    final linePath = Path()
      ..moveTo(xFor(0), yFor(visibleEntries[0].weight));
    for (int i = 1; i < visibleEntries.length; i++) {
      linePath.lineTo(xFor(i), yFor(visibleEntries[i].weight));
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.saffron500
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Dots + date labels
    final dotPaint = Paint()..color = AppColors.saffron500;
    final dateLabelStyle = TextStyle(
      fontSize: 9,
      color: AppColors.neutral400,
      fontFamily: 'PlusJakartaSans',
    );
    for (int i = 0; i < visibleEntries.length; i++) {
      final x = xFor(i);
      final y = yFor(visibleEntries[i].weight);
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
      canvas.drawCircle(Offset(x, y), 2.5, Paint()..color = Colors.white);

      // Show first, last and every 7th label
      if (i == 0 || i == visibleEntries.length - 1 || i % 7 == 0) {
        final d = visibleEntries[i].date;
        final label = '${d.day}/${d.month}';
        final tp = TextPainter(
          text: TextSpan(text: label, style: dateLabelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, padT + chartH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(_WeightChartPainter old) =>
      old.progress != progress || old.entries != entries;
}


// ── Empty / Skeleton ──────────────────────────────────────────────────────────

class _EmptyChart extends StatelessWidget {
  final double currentWeight;
  final double? targetWeight;
  final VoidCallback onLog;

  const _EmptyChart({
    required this.currentWeight,
    required this.targetWeight,
    required this.onLog,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: Column(
        children: [
          const Text('📈', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text('Start tracking your weight', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          Text(
            'Log your weight daily to see a trend chart here',
            style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
            textAlign: TextAlign.center,
          ),
          if (targetWeight != null) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _GoalPill('Current', '${currentWeight.toStringAsFixed(1)}kg',
                    AppColors.saffron500),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.arrow_forward, size: 16, color: AppColors.neutral400),
                ),
                _GoalPill('Target', '${targetWeight!.toStringAsFixed(1)}kg',
                    AppColors.leaf500),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _GoalPill(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTypography.labelMd
                .copyWith(color: color, fontWeight: FontWeight.w800)),
        Text(label,
            style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
      ],
    );
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral100),
      ),
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final String? sublabel;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.sublabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 8),
            Text(value,
                style: AppTypography.numericLg
                    .copyWith(fontWeight: FontWeight.w800)),
            Text(label,
                style: AppTypography.bodySm
                    .copyWith(color: AppColors.neutral500)),
            if (sublabel != null)
              Text(sublabel!,
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.neutral400)),
          ],
        ),
      ),
    );
  }
}
