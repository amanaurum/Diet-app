import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final activityTodayProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return null;
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final res = await sp
      .from('activity_logs')
      .select()
      .eq('user_id', uid)
      .eq('log_date', today)
      .maybeSingle();
  return res;
});

final activityWeekProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return [];
  final weekAgo = DateTime.now().subtract(const Duration(days: 7));
  final res = await sp
      .from('activity_logs')
      .select()
      .eq('user_id', uid)
      .gte('log_date', weekAgo.toIso8601String().substring(0, 10))
      .order('log_date', ascending: false);
  return List<Map<String, dynamic>>.from(res);
});

// ── Screen ───────────────────────────────────────────────────────────────────

class WearablesScreen extends ConsumerStatefulWidget {
  const WearablesScreen({super.key});

  @override
  ConsumerState<WearablesScreen> createState() => _WearablesScreenState();
}

class _WearablesScreenState extends ConsumerState<WearablesScreen> {
  final _stepsCtrl = TextEditingController();
  final _sleepCtrl = TextEditingController();
  final _heartCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _stepsCtrl.dispose();
    _sleepCtrl.dispose();
    _heartCtrl.dispose();
    super.dispose();
  }

  Future<void> _logActivity() async {
    final steps = int.tryParse(_stepsCtrl.text);
    final sleep = double.tryParse(_sleepCtrl.text);
    final heart = int.tryParse(_heartCtrl.text);
    if (steps == null && sleep == null && heart == null) return;

    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    try {
      final sp = ref.read(supabaseProvider);
      final uid = sp.auth.currentUser!.id;
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final caloriesBurned = steps != null ? (steps * 0.04).round() : null;

      await sp.from('activity_logs').upsert({
        'user_id': uid,
        'log_date': today,
        if (steps != null) 'steps': steps,
        if (caloriesBurned != null) 'calories_burned': caloriesBurned,
        if (heart != null) 'heart_rate_avg': heart,
        if (sleep != null) 'sleep_hours': sleep,
        'source': 'manual',
      });
      _stepsCtrl.clear();
      _sleepCtrl.clear();
      _heartCtrl.clear();
      ref.invalidate(activityTodayProvider);
      ref.invalidate(activityWeekProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Activity logged!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error500),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayAsync = ref.watch(activityTodayProvider);
    final weekAsync = ref.watch(activityWeekProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Activity & Wellness', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today's summary
            todayAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (today) {
                if (today == null) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    gradient: AppColors.saffronGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Today', style: AppTypography.labelLg.copyWith(color: Colors.white)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _TodayStat(icon: Icons.directions_walk, value: '${today['steps'] ?? 0}', label: 'Steps'),
                          _TodayStat(icon: Icons.local_fire_department, value: '${today['calories_burned'] ?? 0}', label: 'kcal'),
                          _TodayStat(icon: Icons.bedtime, value: '${today['sleep_hours'] ?? '-'}h', label: 'Sleep'),
                          _TodayStat(icon: Icons.favorite, value: '${today['heart_rate_avg'] ?? '-'}', label: 'BPM'),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            // Manual log
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.neutral200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Log Activity', style: AppTypography.labelLg),
                  const SizedBox(height: 12),
                  _InputField(controller: _stepsCtrl, label: 'Steps', hint: 'e.g. 8000', icon: Icons.directions_walk),
                  const SizedBox(height: 10),
                  _InputField(controller: _sleepCtrl, label: 'Sleep (hours)', hint: 'e.g. 7.5', icon: Icons.bedtime),
                  const SizedBox(height: 10),
                  _InputField(controller: _heartCtrl, label: 'Heart Rate (avg BPM)', hint: 'e.g. 72', icon: Icons.favorite),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _logActivity,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.leaf500,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _saving
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text('Log Today\'s Activity', style: AppTypography.labelMd.copyWith(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Apple Health / Google Fit card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.info100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.watch, color: AppColors.info500),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Auto-sync coming soon', style: AppTypography.labelMd.copyWith(color: AppColors.info500)),
                        Text(
                          'Apple Health, Google Fit, and wearable sync in the next update.',
                          style: AppTypography.bodySm.copyWith(color: AppColors.neutral600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Weekly history
            Text('This Week', style: AppTypography.headingMd),
            const SizedBox(height: 10),
            weekAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (days) {
                if (days.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('No activity logged this week', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
                    ),
                  );
                }
                return Column(
                  children: days.map((d) {
                    final date = d['log_date'] as String? ?? '';
                    final steps = d['steps'] as int? ?? 0;
                    final cal = d['calories_burned'] as int? ?? 0;
                    final sleep = d['sleep_hours'];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 60, child: Text(date.substring(5), style: AppTypography.labelMd)),
                          Expanded(child: Text('$steps steps', style: AppTypography.bodySm)),
                          Text('$cal kcal', style: AppTypography.bodySm.copyWith(color: AppColors.saffron500)),
                          if (sleep != null) ...[
                            const SizedBox(width: 10),
                            Text('${sleep}h \u{1F634}', style: AppTypography.bodySm),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _TodayStat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.labelLg.copyWith(color: Colors.white)),
        Text(label, style: AppTypography.bodySm.copyWith(color: Colors.white70, fontSize: 10)),
      ],
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  const _InputField({required this.controller, required this.label, required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, size: 20, color: AppColors.neutral400),
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
