import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../models/fasting_models.dart';
import '../providers/fasting_provider.dart';

class FastingScreen extends ConsumerWidget {
  const FastingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFastAsync = ref.watch(activeFastProvider);

    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: AppColors.surface0,
        elevation: 0,
        title: const Text('Fasting', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.surface300),
        ),
      ),
      body: activeFastAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.neon500),
        ),
        error: (_, __) => const _NoFastView(),
        data: (session) => session != null && session.isActive
            ? _ActiveFastView(session: session)
            : const _NoFastView(),
      ),
    );
  }
}

// ── No Fast View ──────────────────────────────────────────────────────────────

class _NoFastView extends ConsumerWidget {
  const _NoFastView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingAsync = ref.watch(upcomingFastsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        // Idle ring
        Center(
          child: _IdleRing(),
        ),
        const SizedBox(height: 32),

        const Text('Start a Fast', style: AppTypography.headingLg),
        const SizedBox(height: 4),
        Text(
          'Choose a fasting type to begin tracking',
          style: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: 20),

        // Fast type grid
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
          ),
          itemCount: FastingType.values.length,
          itemBuilder: (context, i) {
            final type = FastingType.values[i];
            return _FastTypeCard(
              type: type,
              onTap: () => _startFast(context, ref, type),
            );
          },
        ),

        const SizedBox(height: 32),

        // Upcoming fasts
        const Text('Upcoming Religious Fasts', style: AppTypography.headingMd),
        const SizedBox(height: 12),
        upcomingAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: AppColors.neon500),
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (fasts) => Column(
            children: fasts
                .map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _UpcomingFastCard(fast: f),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  void _startFast(BuildContext context, WidgetRef ref, FastingType type) {
    if (type == FastingType.custom) {
      _showCustomDurationSheet(context, ref);
    } else {
      _showStartConfirmSheet(context, ref, type, null);
    }
  }

  void _showCustomDurationSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CustomDurationSheet(ref: ref),
    );
  }

  void _showStartConfirmSheet(
    BuildContext context,
    WidgetRef ref,
    FastingType type,
    double? customHours,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _StartFastSheet(
        type: type,
        customHours: customHours,
        ref: ref,
      ),
    );
  }
}

// ── Active Fast View ──────────────────────────────────────────────────────────

class _ActiveFastView extends ConsumerStatefulWidget {
  final FastSession session;
  const _ActiveFastView({required this.session});

  @override
  ConsumerState<_ActiveFastView> createState() => _ActiveFastViewState();
}

class _ActiveFastViewState extends ConsumerState<_ActiveFastView>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Refresh elapsed time every second
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {});
        _startTimer();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final elapsed = session.elapsed;
    final isCompleted = session.isCompleted;
    final progress = session.progressFraction;

    final elapsedStr = _formatDuration(elapsed);
    final targetStr = session.targetDuration != null
        ? '/ ${_formatDuration(session.targetDuration!)}'
        : '';

    final startLabel =
        'Started at ${_formatTime(session.startTime)}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      children: [
        // Completion banner
        if (isCompleted) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.leaf100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.leaf400),
            ),
            child: Row(
              children: [
                const Text('🎉', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fast Complete!',
                        style: AppTypography.labelLg
                            .copyWith(color: AppColors.leaf600),
                      ),
                      Text(
                        'You fasted for ${_formatDuration(elapsed)}',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.leaf500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],

        // Progress ring
        Center(
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (_, __) => Transform.scale(
              scale: isCompleted ? 1.0 : _pulseAnimation.value,
              child: _FastingRing(
                progress: progress,
                elapsedStr: elapsedStr,
                targetStr: targetStr,
                isCompleted: isCompleted,
                percentComplete: (progress * 100).round(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Type and start labels
        Center(
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface100,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.neon200),
                ),
                child: Text(
                  '${session.type.emoji} ${session.type.label}',
                  style: AppTypography.labelMd
                      .copyWith(color: AppColors.neon600),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                startLabel,
                style: AppTypography.bodySm
                    .copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Break fast button
        ThaliButton(
          label: 'Break Fast',
          variant: ThaliButtonVariant.destructive,
          onTap: () => _showBreakFastDialog(context),
        ),
        const SizedBox(height: 32),

        // Tips section
        Text('Tips for ${session.type.label}', style: AppTypography.headingMd),
        const SizedBox(height: 12),
        ...session.type.tips.asMap().entries.map(
              (e) => _TipRow(index: e.key + 1, text: e.value),
            ),

        if (session.type.allowedFoods.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('What you can eat', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.leaf50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.leaf100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: session.type.allowedFoods
                  .map((food) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('✓ ',
                                style: TextStyle(
                                    color: AppColors.leaf500,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14)),
                            Expanded(
                              child: Text(
                                food,
                                style: AppTypography.bodyMd
                                    .copyWith(color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  void _showBreakFastDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Break your fast?'),
        titleTextStyle: AppTypography.headingMd,
        content: Text(
          'Your fast has been running for ${_formatDuration(widget.session.elapsed)}. Are you sure you want to end it now?',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Keep Going',
              style: AppTypography.labelMd
                  .copyWith(color: AppColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final id = widget.session.id;
              if (id == null) return;
              final elapsed = widget.session.elapsed;
              await ref.read(fastingActionsProvider).endFast(id);
              if (!mounted) return;
              unawaited(awardXP(ref, 'fasting_completed', context: context));
              final messenger = ScaffoldMessenger.of(context);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    'Fast ended after ${_formatDuration(elapsed)}',
                    style: AppTypography.bodyMd
                        .copyWith(color: Colors.white),
                  ),
                  backgroundColor: AppColors.textPrimary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            child: Text(
              'End Fast',
              style: AppTypography.labelMd
                  .copyWith(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ampm';
  }
}

// ── Fasting Progress Ring ─────────────────────────────────────────────────────

class _FastingRing extends StatelessWidget {
  final double progress;
  final String elapsedStr;
  final String targetStr;
  final bool isCompleted;
  final int percentComplete;

  const _FastingRing({
    required this.progress,
    required this.elapsedStr,
    required this.targetStr,
    required this.isCompleted,
    required this.percentComplete,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: progress),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOut,
      builder: (context, animatedProgress, _) => SizedBox(
        width: 240,
        height: 240,
        child: CustomPaint(
          painter: _FastRingPainter(
            progress: animatedProgress,
            isCompleted: isCompleted,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCompleted)
                  const Text('🎉', style: TextStyle(fontSize: 32)),
                Text(
                  elapsedStr,
                  style: AppTypography.numericLg.copyWith(
                    color: isCompleted
                        ? AppColors.leaf500
                        : AppColors.textPrimary,
                  ),
                ),
                if (targetStr.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    targetStr,
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.textDisabled),
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.leaf100
                        : AppColors.surface100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isCompleted
                        ? 'Complete!'
                        : '$percentComplete%',
                    style: AppTypography.labelSm.copyWith(
                      color: isCompleted
                          ? AppColors.leaf600
                          : AppColors.neon600,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FastRingPainter extends CustomPainter {
  final double progress;
  final bool isCompleted;

  _FastRingPainter({required this.progress, required this.isCompleted});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 16;
    const strokeWidth = 16.0;
    const startAngle = -math.pi / 2;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surface300
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0) return;

    final sweepAngle = 2 * math.pi * progress;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final progressColors = isCompleted
        ? [AppColors.leaf400, AppColors.leaf500]
        : [AppColors.neon300, AppColors.neon500];

    final paint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: progressColors,
        stops: const [0.0, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

    // Glow tip
    if (progress < 1.0) {
      final tipAngle = startAngle + sweepAngle;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);
      final tipColor = isCompleted ? AppColors.leaf500 : AppColors.neon500;
      canvas.drawCircle(
        Offset(tipX, tipY),
        strokeWidth / 2 + 2,
        Paint()
          ..color = tipColor.withValues(alpha: 0.3)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset(tipX, tipY),
        strokeWidth / 2 - 1,
        Paint()
          ..color = tipColor
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_FastRingPainter old) =>
      old.progress != progress || old.isCompleted != isCompleted;
}

// ── Idle Ring ─────────────────────────────────────────────────────────────────

class _IdleRing extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: CustomPaint(
        painter: _IdleRingPainter(),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⏱️', style: TextStyle(fontSize: 36)),
              const SizedBox(height: 8),
              Text(
                'Not Fasting',
                style: AppTypography.headingMd
                    .copyWith(color: AppColors.textDisabled),
              ),
              Text(
                'Tap a type below',
                style: AppTypography.bodySm
                    .copyWith(color: AppColors.textDisabled),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdleRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 14;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surface300
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14.0
        ..strokeCap = StrokeCap.round,
    );
    // Draw a small dashed arc indicator
    final paint = Paint()
      ..color = AppColors.surface400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      0.15 * math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_IdleRingPainter old) => false;
}

// ── Fast Type Card ────────────────────────────────────────────────────────────

class _FastTypeCard extends StatelessWidget {
  final FastingType type;
  final VoidCallback onTap;

  const _FastTypeCard({required this.type, required this.onTap});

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
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surface300),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(type.emoji, style: const TextStyle(fontSize: 28)),
            const Spacer(),
            Text(
              type.label,
              style: AppTypography.labelMd
                  .copyWith(color: AppColors.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              type.description,
              style: AppTypography.labelSm
                  .copyWith(color: AppColors.textDisabled),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Upcoming Fast Card ────────────────────────────────────────────────────────

class _UpcomingFastCard extends StatelessWidget {
  final UpcomingFast fast;
  const _UpcomingFastCard({required this.fast});

  @override
  Widget build(BuildContext context) {
    final days = fast.daysUntil;
    final daysLabel = days == 0
        ? 'Today'
        : days == 1
            ? 'Tomorrow'
            : 'In $days days';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surface300),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface300,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                fast.type.emoji,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fast.name, style: AppTypography.labelLg),
                const SizedBox(height: 2),
                Text(
                  fast.description,
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.textTertiary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.neon500,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              daysLabel,
              style: AppTypography.labelSm
                  .copyWith(color: AppColors.surface100, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Start Fast Sheet ──────────────────────────────────────────────────────────

class _StartFastSheet extends ConsumerStatefulWidget {
  final FastingType type;
  final double? customHours;
  final WidgetRef ref;

  const _StartFastSheet({
    required this.type,
    this.customHours,
    required this.ref,
  });

  @override
  ConsumerState<_StartFastSheet> createState() => _StartFastSheetState();
}

class _StartFastSheetState extends ConsumerState<_StartFastSheet> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Text(widget.type.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.type.label, style: AppTypography.headingMd),
                  Text(
                    widget.type.description,
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (widget.type.targetHours != null || widget.customHours != null)
            _InfoRow(
              icon: '⏰',
              label: 'Target duration',
              value:
                  '${(widget.customHours ?? widget.type.targetHours)?.toStringAsFixed(0)} hours',
            ),
          _InfoRow(
            icon: '🕐',
            label: 'Start time',
            value: _formatTime(DateTime.now()),
          ),
          if (widget.type.targetHours != null || widget.customHours != null)
            _InfoRow(
              icon: '🍽️',
              label: 'Eat at',
              value: _formatTime(
                DateTime.now().add(
                  Duration(
                    minutes: ((widget.customHours ?? widget.type.targetHours ?? 16) * 60).round(),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          ThaliButton(
            label: 'Start Fasting',
            isLoading: _isLoading,
            onTap: _startFast,
          ),
        ],
      ),
    );
  }

  Future<void> _startFast() async {
    setState(() => _isLoading = true);
    try {
      await widget.ref.read(fastingActionsProvider).startFast(
            type: widget.type,
            customTargetHours: widget.customHours,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start fast: ${e.toString()}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ampm';
  }
}

// ── Custom Duration Sheet ─────────────────────────────────────────────────────

class _CustomDurationSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _CustomDurationSheet({required this.ref});

  @override
  ConsumerState<_CustomDurationSheet> createState() =>
      _CustomDurationSheetState();
}

class _CustomDurationSheetState extends ConsumerState<_CustomDurationSheet> {
  double _hours = 16;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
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
          const Row(
            children: [
              Text('⚙️', style: TextStyle(fontSize: 32)),
              SizedBox(width: 12),
              Text('Custom Fast', style: AppTypography.headingMd),
            ],
          ),
          const SizedBox(height: 20),
          // Value display
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surface300),
            ),
            child: Center(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: _hours.toInt().toString(),
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neon500,
                        height: 1,
                      ),
                    ),
                    TextSpan(
                      text: '  hours',
                      style: AppTypography.bodyLg.copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: AppColors.neon500,
              inactiveTrackColor: AppColors.surface300,
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 13, elevation: 4),
              overlayColor: AppColors.neon500.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: _hours,
              min: 4,
              max: 24,
              divisions: 20,
              label: '${_hours.toInt()}h',
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => _hours = v.roundToDouble());
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('4 hours',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.textDisabled)),
                Text('24 hours',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.textDisabled)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ThaliButton(
            label: 'Start ${_hours.toInt()}h Fast',
            isLoading: _isLoading,
            onTap: _startCustomFast,
          ),
        ],
      ),
    );
  }

  Future<void> _startCustomFast() async {
    setState(() => _isLoading = true);
    try {
      await widget.ref.read(fastingActionsProvider).startFast(
            type: FastingType.custom,
            customTargetHours: _hours,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start fast: ${e.toString()}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ── Shared sub-widgets ────────────────────────────────────────────────────────

class _TipRow extends StatelessWidget {
  final int index;
  final String text;
  const _TipRow({required this.index, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.surface300,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.neon600,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style:
                  AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.textSecondary)),
          ),
          Text(value,
              style: AppTypography.labelMd
                  .copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
