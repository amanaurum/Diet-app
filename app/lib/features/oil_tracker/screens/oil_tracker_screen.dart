import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';
// Supabase access via auth_provider's supabaseProvider

// ── Models ───────────────────────────────────────────────────────────────────

class _OilType {
  final String name;
  final String emoji;
  final double calPerMl;
  final double fatPerMl;
  const _OilType(this.name, this.emoji, this.calPerMl, this.fatPerMl);
}

const _oilTypes = [
  _OilType('Mustard Oil', '🟡', 8.8, 1.0),
  _OilType('Coconut Oil', '🥥', 8.6, 1.0),
  _OilType('Ghee', '🧈', 9.0, 1.0),
  _OilType('Sunflower Oil', '🌻', 8.8, 1.0),
  _OilType('Groundnut Oil', '🥜', 8.8, 1.0),
  _OilType('Olive Oil', '🫒', 8.8, 1.0),
  _OilType('Sesame Oil', '🟤', 8.8, 1.0),
  _OilType('Rice Bran Oil', '🌾', 8.8, 1.0),
];

class _AmountOption {
  final String label;
  final double ml;
  const _AmountOption(this.label, this.ml);
}

const _amounts = [
  _AmountOption('1 tsp', 5),
  _AmountOption('2 tsp', 10),
  _AmountOption('1 tbsp', 15),
  _AmountOption('2 tbsp', 30),
  _AmountOption('¼ cup', 60),
];

const _usageTypes = ['Tadka', 'Cooking', 'Deep Fry', 'Drizzle', 'Paratha'];

// ── Provider ─────────────────────────────────────────────────────────────────

final todayOilLogsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return [];
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final res = await sp
      .from('oil_logs')
      .select()
      .eq('user_id', uid)
      .gte('logged_at', '${today}T00:00:00')
      .lte('logged_at', '${today}T23:59:59')
      .order('logged_at', ascending: false);
  return List<Map<String, dynamic>>.from(res);
});

// ── Screen ───────────────────────────────────────────────────────────────────

class OilTrackerScreen extends ConsumerStatefulWidget {
  const OilTrackerScreen({super.key});

  @override
  ConsumerState<OilTrackerScreen> createState() => _OilTrackerScreenState();
}

class _OilTrackerScreenState extends ConsumerState<OilTrackerScreen> {
  int _selectedOil = 0;
  int _selectedAmount = 0;
  int _selectedUsage = 0;
  bool _saving = false;

  double get _calories => _oilTypes[_selectedOil].calPerMl * _amounts[_selectedAmount].ml;
  double get _fat => _oilTypes[_selectedOil].fatPerMl * _amounts[_selectedAmount].ml;

  Future<void> _logOil() async {
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();
    try {
      final sp = ref.read(supabaseProvider);
      final uid = sp.auth.currentUser!.id;
      await sp.from('oil_logs').insert({
        'user_id': uid,
        'oil_type': _oilTypes[_selectedOil].name,
        'amount_ml': _amounts[_selectedAmount].ml,
        'usage_type': _usageTypes[_selectedUsage],
        'calories': _calories.round(),
        'fat_g': _fat,
      });
      ref.invalidate(todayOilLogsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logged ${_amounts[_selectedAmount].label} ${_oilTypes[_selectedOil].name}')),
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
    final logsAsync = ref.watch(todayOilLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Cooking Oil Tracker', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Oil type selector
            Text('Choose Oil', style: AppTypography.labelLg),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_oilTypes.length, (i) {
                final oil = _oilTypes[i];
                final selected = _selectedOil == i;
                return ChoiceChip(
                  label: Text('${oil.emoji} ${oil.name}'),
                  selected: selected,
                  selectedColor: AppColors.turmeric400.withValues(alpha: 0.3),
                  onSelected: (_) => setState(() => _selectedOil = i),
                );
              }),
            ),
            const SizedBox(height: 20),

            // Amount selector
            Text('Amount', style: AppTypography.labelLg),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_amounts.length, (i) {
                final selected = _selectedAmount == i;
                return ChoiceChip(
                  label: Text(_amounts[i].label),
                  selected: selected,
                  selectedColor: AppColors.saffron400.withValues(alpha: 0.3),
                  onSelected: (_) => setState(() => _selectedAmount = i),
                );
              }),
            ),
            const SizedBox(height: 20),

            // Usage type
            Text('Used For', style: AppTypography.labelLg),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_usageTypes.length, (i) {
                final selected = _selectedUsage == i;
                return ChoiceChip(
                  label: Text(_usageTypes[i]),
                  selected: selected,
                  selectedColor: AppColors.leaf500.withValues(alpha: 0.3),
                  onSelected: (_) => setState(() => _selectedUsage = i),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Calorie preview card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.turmeric100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.turmeric400.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NutrientChip(label: 'Calories', value: '${_calories.round()} kcal', color: AppColors.saffron500),
                  _NutrientChip(label: 'Fat', value: '${_fat.toStringAsFixed(1)} g', color: AppColors.turmeric500),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Log button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _saving ? null : _logOil,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.saffron500,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('Log Oil', style: AppTypography.labelLg.copyWith(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 28),

            // Today's summary
            Text("Today's Oil Log", style: AppTypography.headingMd),
            const SizedBox(height: 10),
            logsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (logs) {
                if (logs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('No oil logged today', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
                    ),
                  );
                }
                final totalCal = logs.fold<double>(0, (s, l) => s + (l['calories'] as num? ?? 0).toDouble());
                return Column(
                  children: [
                    if (totalCal > 400)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error500.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber, color: AppColors.error500, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'ICMR recommends <20g visible fat/day (~180 kcal). You\'re at ${totalCal.round()} kcal from oil.',
                                style: AppTypography.bodySm.copyWith(color: AppColors.error500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ...logs.map((l) => _OilLogTile(log: l)),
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

class _NutrientChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _NutrientChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTypography.headingMd.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
      ],
    );
  }
}

class _OilLogTile extends StatelessWidget {
  final Map<String, dynamic> log;
  const _OilLogTile({required this.log});

  @override
  Widget build(BuildContext context) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log['oil_type'] ?? '', style: AppTypography.labelMd),
                const SizedBox(height: 2),
                Text(
                  '${(log['amount_ml'] as num?)?.toStringAsFixed(0) ?? '?'} ml · ${log['usage_type'] ?? ''}',
                  style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                ),
              ],
            ),
          ),
          Text(
            '${(log['calories'] as num?)?.round() ?? '?'} kcal',
            style: AppTypography.labelMd.copyWith(color: AppColors.saffron500),
          ),
        ],
      ),
    );
  }
}
