import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailySummaryProvider);
    final profileAsync = ref.watch(userProfileProvider);

    final waterMl = summaryAsync.valueOrNull?.waterMl ?? 0;
    final targetMl = profileAsync.valueOrNull?.targets?.waterMl ?? 2500;
    final progress = targetMl > 0 ? (waterMl / targetMl).clamp(0.0, 1.0) : 0.0;
    final waterL = (waterMl / 1000).toStringAsFixed(1);
    final targetL = (targetMl / 1000).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Water Tracker', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Wave progress
            _WaterBottle(progress: progress),
            const SizedBox(height: 24),
            Text(
              '${waterL}L',
              style: AppTypography.numericXL.copyWith(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: AppColors.info500,
              ),
            ),
            Text(
              'of ${targetL}L goal',
              style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
            ),
            const SizedBox(height: 40),
            // Quick-add buttons
            Text('Quick add', style: AppTypography.headingMd),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: AppConstants.waterOptions.map((opt) {
                return _WaterChip(
                  option: opt,
                  onTap: () => _logWater(context, ref, opt.ml),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logWater(BuildContext context, WidgetRef ref, int ml) async {
    HapticFeedback.lightImpact();
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;
    final supabase = ref.read(supabaseProvider);
    await supabase.from('water_logs').insert({
      'user_id': authUser.id,
      'amount_ml': ml,
      'logged_at': DateTime.now().toUtc().toIso8601String(),
    });
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${ml}ml 💧'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

class _WaterBottle extends StatelessWidget {
  final double progress;
  const _WaterBottle({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(60),
        border: Border.all(color: AppColors.info500.withOpacity(0.3), width: 2),
        color: AppColors.neutral50,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              height: 200 * progress,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              '💧',
              style: TextStyle(
                fontSize: 40,
                shadows: [Shadow(color: Colors.white.withOpacity(0.8), blurRadius: 8)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterChip extends StatelessWidget {
  final WaterOption option;
  final VoidCallback onTap;

  const _WaterChip({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          children: [
            Text(option.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(option.label, style: AppTypography.labelMd.copyWith(color: AppColors.info500)),
            Text(
              '${option.ml}ml',
              style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
            ),
          ],
        ),
      ),
    );
  }
}
