import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final cgmReadingsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return [];
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));
  final res = await sp
      .from('cgm_readings')
      .select()
      .eq('user_id', uid)
      .gte('measured_at', weekAgo.toIso8601String())
      .order('measured_at', ascending: false);
  return List<Map<String, dynamic>>.from(res);
});

// ── Screen ───────────────────────────────────────────────────────────────────

class CgmScreen extends ConsumerStatefulWidget {
  const CgmScreen({super.key});

  @override
  ConsumerState<CgmScreen> createState() => _CgmScreenState();
}

class _CgmScreenState extends ConsumerState<CgmScreen> {
  final _glucoseCtrl = TextEditingController();
  String _source = 'manual';
  bool _saving = false;

  @override
  void dispose() {
    _glucoseCtrl.dispose();
    super.dispose();
  }

  Future<void> _logReading() async {
    final val = double.tryParse(_glucoseCtrl.text);
    if (val == null || val <= 0) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    try {
      final sp = ref.read(supabaseProvider);
      await sp.from('cgm_readings').insert({
        'user_id': sp.auth.currentUser!.id,
        'glucose_mg_dl': val,
        'source': _source,
        'measured_at': DateTime.now().toUtc().toIso8601String(),
      });
      _glucoseCtrl.clear();
      ref.invalidate(cgmReadingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logged ${val.round()} mg/dL')),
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

  Color _glucoseColor(double val) {
    if (val < 70) return AppColors.info500;
    if (val <= 140) return AppColors.leaf500;
    if (val <= 200) return AppColors.warning500;
    return AppColors.error500;
  }

  String _glucoseLabel(double val) {
    if (val < 70) return 'Low';
    if (val <= 100) return 'Normal';
    if (val <= 140) return 'Pre-meal OK';
    if (val <= 200) return 'Elevated';
    return 'High';
  }

  @override
  Widget build(BuildContext context) {
    final readingsAsync = ref.watch(cgmReadingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Glucose Monitor', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick log card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF0F7FF), Color(0xFFE8F4FD)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.info500.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Log Glucose Reading', style: AppTypography.labelLg),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _glucoseCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: 'mg/dL',
                            suffixText: 'mg/dL',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: _saving ? null : _logReading,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.info500,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        ),
                        child: _saving
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Log'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ['manual', 'dexcom', 'libre'].map((s) {
                      return ChoiceChip(
                        label: Text(s[0].toUpperCase() + s.substring(1)),
                        selected: _source == s,
                        selectedColor: AppColors.info500.withValues(alpha: 0.2),
                        onSelected: (_) => setState(() => _source = s),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Info cards
            _InfoCard(
              icon: Icons.device_thermostat,
              title: 'CGM Sync Coming Soon',
              body: 'Dexcom Share and Abbott LibreLink integration is in development. '
                  'For now, log readings manually after checking your device.',
              color: AppColors.info500,
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.restaurant,
              title: 'Meal-Glucose Correlation',
              body: 'Log meals and glucose together to see which foods spike your sugar. '
                  'AI analysis requires 3+ days of data.',
              color: AppColors.saffron500,
            ),
            const SizedBox(height: 20),

            // Readings list
            Text('Recent Readings', style: AppTypography.headingMd),
            const SizedBox(height: 10),
            readingsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (readings) {
                if (readings.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        children: [
                          const Text('\u{1FA78}', style: TextStyle(fontSize: 40)),
                          const SizedBox(height: 8),
                          Text('No readings yet', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
                        ],
                      ),
                    ),
                  );
                }

                // Summary stats
                final vals = readings.map((r) => (r['glucose_mg_dl'] as num).toDouble()).toList();
                final avg = vals.reduce((a, b) => a + b) / vals.length;
                final inRange = vals.where((v) => v >= 70 && v <= 140).length;
                final inRangePct = (inRange / vals.length * 100).round();

                return Column(
                  children: [
                    // Stats row
                    Row(
                      children: [
                        Expanded(child: _StatChip(label: 'Average', value: '${avg.round()} mg/dL', color: _glucoseColor(avg))),
                        const SizedBox(width: 10),
                        Expanded(child: _StatChip(label: 'In Range', value: '$inRangePct%', color: inRangePct >= 70 ? AppColors.leaf500 : AppColors.warning500)),
                        const SizedBox(width: 10),
                        Expanded(child: _StatChip(label: 'Readings', value: '${vals.length}', color: AppColors.neutral600)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...readings.take(20).map((r) {
                      final glucose = (r['glucose_mg_dl'] as num).toDouble();
                      final time = DateTime.tryParse(r['measured_at'] ?? '');
                      final src = r['source'] as String? ?? 'manual';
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
                            Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(color: _glucoseColor(glucose), shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${glucose.round()} mg/dL', style: AppTypography.labelMd),
                                  Text(
                                    '${_glucoseLabel(glucose)} \u{2022} $src',
                                    style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                                  ),
                                ],
                              ),
                            ),
                            if (time != null)
                              Text(
                                '${time.toLocal().hour}:${time.toLocal().minute.toString().padLeft(2, '0')}',
                                style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
                              ),
                          ],
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _InfoCard({required this.icon, required this.title, required this.body, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelMd.copyWith(color: color)),
                const SizedBox(height: 4),
                Text(body, style: AppTypography.bodySm.copyWith(color: AppColors.neutral600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(value, style: AppTypography.labelLg.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500, fontSize: 10)),
        ],
      ),
    );
  }
}
