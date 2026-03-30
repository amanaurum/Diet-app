import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';
// ── Models ───────────────────────────────────────────────────────────────────

class _MilkType {
  final String name;
  final String emoji;
  final double calPer100ml;
  final double fatPer100ml;
  final double proteinPer100ml;
  const _MilkType(this.name, this.emoji, this.calPer100ml, this.fatPer100ml, this.proteinPer100ml);
}

const _milkTypes = [
  _MilkType('Full Cream', '🥛', 65, 3.5, 3.3),
  _MilkType('Toned', '🥛', 50, 1.5, 3.3),
  _MilkType('Double Toned', '🥛', 35, 0.5, 3.5),
  _MilkType('Skimmed', '🥛', 27, 0.1, 3.5),
  _MilkType('Oat Milk', '🌾', 45, 1.5, 1.0),
  _MilkType('Almond Milk', '🌰', 15, 1.1, 0.5),
  _MilkType('No Milk (Black)', '🫖', 2, 0, 0),
];

class _SugarType {
  final String name;
  final String emoji;
  final double calPerTsp; // per 5g tsp
  const _SugarType(this.name, this.emoji, this.calPerTsp);
}

const _sugarTypes = [
  _SugarType('White Sugar', '🍬', 20),
  _SugarType('Jaggery (Gur)', '🟤', 18),
  _SugarType('Honey', '🍯', 21),
  _SugarType('Stevia', '🌿', 0),
  _SugarType('No Sugar', '❌', 0),
];

// ── Provider ─────────────────────────────────────────────────────────────────

final todayChaiLogsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = ref.watch(authProvider).value;
  if (user == null) return [];
  final now = DateTime.now();
  final dayStart = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
  final dayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59).toUtc().toIso8601String();
  try {
    final res = await supabase
        .from('chai_logs')
        .select()
        .eq('user_id', user.id)
        .gte('logged_at', dayStart)
        .lte('logged_at', dayEnd)
        .order('logged_at', ascending: false);
    return (res as List).cast<Map<String, dynamic>>();
  } catch (_) {
    return [];
  }
});

// ── Screen ───────────────────────────────────────────────────────────────────

class ChaiCalculatorScreen extends ConsumerStatefulWidget {
  const ChaiCalculatorScreen({super.key});

  @override
  ConsumerState<ChaiCalculatorScreen> createState() => _ChaiCalculatorScreenState();
}

class _ChaiCalculatorScreenState extends ConsumerState<ChaiCalculatorScreen> {
  // Defaults: typical Indian cutting chai
  int _cupSizeMl = 150; // cutting chai
  _MilkType _milk = _milkTypes[0]; // full cream
  int _milkPercent = 40; // 40% milk ratio
  _SugarType _sugar = _sugarTypes[0]; // white sugar
  int _sugarTsp = 2;
  final Map<String, bool> _addIns = {
    'Ginger (Adrak)': false,
    'Cardamom (Elaichi)': false,
    'Masala': false,
    'Lemongrass': false,
  };

  static const _cupSizes = [
    (100, 'Cutting', '☕'),
    (150, 'Regular', '🍵'),
    (200, 'Large', '🫖'),
    (300, 'Kulhad XL', '🏺'),
  ];

  // ── Calorie calculation ──────────────────────────────────────────────────

  double get _milkMl => _cupSizeMl * _milkPercent / 100;
  double get _milkCalories => _milk.calPer100ml * _milkMl / 100;
  double get _milkFat => _milk.fatPer100ml * _milkMl / 100;
  double get _milkProtein => _milk.proteinPer100ml * _milkMl / 100;
  double get _sugarCalories => _sugar.calPerTsp * _sugarTsp;
  double get _teaBaseCalories => 2; // tea leaves ~2 kcal
  double get _addInCalories {
    double extra = 0;
    if (_addIns['Masala'] == true) extra += 5;
    return extra;
  }
  double get _totalCalories => _milkCalories + _sugarCalories + _teaBaseCalories + _addInCalories;
  double get _totalFat => _milkFat;
  double get _totalProtein => _milkProtein;
  double get _totalCarbs => _sugarTsp * 5; // ~5g carbs per tsp sugar

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(todayChaiLogsProvider);
    final todayCount = logsAsync.valueOrNull?.length ?? 0;
    final todayCal = logsAsync.valueOrNull?.fold<double>(
      0, (s, l) => s + (l['calories'] as num? ?? 0).toDouble(),
    ) ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Chai Calculator', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Today's chai summary
          if (todayCount > 0) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: todayCal > 200
                    ? AppColors.warning100
                    : AppColors.turmeric500.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: todayCal > 200
                      ? AppColors.warning500.withValues(alpha: 0.3)
                      : AppColors.turmeric500.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Text(todayCal > 200 ? '⚠️' : '☕', style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Today: $todayCount cup${todayCount == 1 ? '' : 's'} · ${todayCal.toStringAsFixed(0)} kcal',
                        style: AppTypography.labelMd,
                      ),
                      if (todayCal > 200)
                        Text(
                          'That\'s a full snack worth of calories just from chai!',
                          style: AppTypography.bodySm.copyWith(color: AppColors.warning500),
                        ),
                    ],
                  )),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Cup size
          Text('Cup Size', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          Row(
            children: _cupSizes.map((c) {
              final (ml, label, emoji) = c;
              final selected = _cupSizeMl == ml;
              return Expanded(child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _cupSizeMl = ml);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.turmeric500.withValues(alpha: 0.12) : AppColors.neutral50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? AppColors.turmeric500 : AppColors.neutral200,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(height: 4),
                      Text(label, style: AppTypography.labelSm.copyWith(
                        color: selected ? AppColors.turmeric500 : AppColors.neutral600,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 10,
                      )),
                      Text('${ml}ml', style: AppTypography.bodySm.copyWith(
                        color: AppColors.neutral400, fontSize: 10,
                      )),
                    ],
                  ),
                ),
              ));
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Milk type
          Text('Milk Type', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _milkTypes.map((m) {
              final selected = _milk.name == m.name;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _milk = m);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.saffron500.withValues(alpha: 0.1) : AppColors.neutral50,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected ? AppColors.saffron500 : AppColors.neutral200,
                    ),
                  ),
                  child: Text(
                    '${m.emoji} ${m.name}',
                    style: AppTypography.labelSm.copyWith(
                      color: selected ? AppColors.saffron500 : AppColors.neutral600,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Milk ratio slider
          Row(
            children: [
              Text('Milk ratio:', style: AppTypography.labelMd),
              const Spacer(),
              Text('$_milkPercent%', style: AppTypography.labelMd.copyWith(
                color: AppColors.saffron500, fontWeight: FontWeight.w700,
              )),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.saffron500,
              inactiveTrackColor: AppColors.neutral100,
              thumbColor: AppColors.saffron500,
              overlayColor: AppColors.saffron500.withValues(alpha: 0.15),
              trackHeight: 4,
            ),
            child: Slider(
              value: _milkPercent.toDouble(),
              min: 0,
              max: 80,
              divisions: 16,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => _milkPercent = v.toInt());
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kadak (strong)', style: AppTypography.bodySm.copyWith(color: AppColors.neutral400, fontSize: 10)),
              Text('Doodh wali', style: AppTypography.bodySm.copyWith(color: AppColors.neutral400, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 24),

          // Sugar
          Text('Sweetener', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sugarTypes.map((s) {
              final selected = _sugar.name == s.name;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _sugar = s);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.turmeric500.withValues(alpha: 0.1) : AppColors.neutral50,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected ? AppColors.turmeric500 : AppColors.neutral200,
                    ),
                  ),
                  child: Text(
                    '${s.emoji} ${s.name}',
                    style: AppTypography.labelSm.copyWith(
                      color: selected ? AppColors.turmeric500 : AppColors.neutral600,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_sugar.calPerTsp > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Teaspoons:', style: AppTypography.labelMd),
                const Spacer(),
                ...List.generate(5, (i) {
                  final n = i + 0; // 0 to 4
                  final selected = _sugarTsp == n;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _sugarTsp = n);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(left: 6),
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.turmeric500 : AppColors.neutral50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selected ? AppColors.turmeric500 : AppColors.neutral200),
                      ),
                      child: Center(child: Text(
                        '$n',
                        style: AppTypography.labelMd.copyWith(
                          color: selected ? Colors.white : AppColors.neutral600,
                        ),
                      )),
                    ),
                  );
                }),
              ],
            ),
          ],
          const SizedBox(height: 24),

          // Add-ins
          Text('Add-ins', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _addIns.entries.map((e) {
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _addIns[e.key] = !e.value);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: e.value ? AppColors.leaf500.withValues(alpha: 0.1) : AppColors.neutral50,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: e.value ? AppColors.leaf500 : AppColors.neutral200,
                    ),
                  ),
                  child: Text(
                    e.value ? '✓ ${e.key}' : e.key,
                    style: AppTypography.labelSm.copyWith(
                      color: e.value ? AppColors.leaf500 : AppColors.neutral600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // Result card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.turmeric500.withValues(alpha: 0.1), AppColors.saffron500.withValues(alpha: 0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.turmeric500.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                const Text('☕', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 8),
                Text('Your Chai', style: AppTypography.headingMd),
                const SizedBox(height: 4),
                Text(
                  '${_cupSizeMl}ml · ${_milk.name} · ${_sugarTsp} tsp ${_sugar.name}',
                  style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NutrientBadge('kcal', _totalCalories.toStringAsFixed(0), AppColors.saffron500),
                    _NutrientBadge('fat', '${_totalFat.toStringAsFixed(1)}g', AppColors.turmeric500),
                    _NutrientBadge('protein', '${_totalProtein.toStringAsFixed(1)}g', AppColors.leaf500),
                    _NutrientBadge('sugar', '${_totalCarbs.toStringAsFixed(0)}g', AppColors.error500),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _logChai(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.turmeric500,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      elevation: 0,
                    ),
                    child: Text('Log This Chai ☕', style: AppTypography.labelLg),
                  ),
                ),
                const SizedBox(height: 12),
                // Health insight
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getHealthInsight(),
                    style: AppTypography.bodySm.copyWith(color: AppColors.neutral600),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _getHealthInsight() {
    if (_totalCalories < 30) return '💚 Great choice! This is a very light chai.';
    if (_totalCalories < 50) return '💛 Moderate calories. 2-3 cups/day is fine.';
    if (_totalCalories < 80) return '🟠 ${_totalCalories.toStringAsFixed(0)} kcal × 3 cups = ${(_totalCalories * 3).toStringAsFixed(0)} kcal/day just from chai. Switch to toned milk to save 30%.';
    return '🔴 Heavy chai! 3 cups/day = ${(_totalCalories * 3).toStringAsFixed(0)} kcal. Try skimmed milk + 1 tsp sugar to cut by 50%.';
  }

  Future<void> _logChai(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final user = ref.read(authProvider).value;
    if (user == null) return;
    final supabase = ref.read(supabaseProvider);
    final addIns = _addIns.entries.where((e) => e.value).map((e) => e.key).toList();
    try {
      await supabase.from('chai_logs').insert({
        'user_id': user.id,
        'cup_size_ml': _cupSizeMl,
        'milk_type': _milk.name,
        'milk_percent': _milkPercent,
        'sugar_type': _sugar.name,
        'sugar_tsp': _sugarTsp,
        'add_ins': addIns,
        'calories': _totalCalories,
        'fat_g': _totalFat,
        'protein_g': _totalProtein,
        'carbs_g': _totalCarbs,
        'logged_at': DateTime.now().toUtc().toIso8601String(),
      });
      ref.invalidate(todayChaiLogsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logged chai (${_totalCalories.toStringAsFixed(0)} kcal) ☕'),
            backgroundColor: AppColors.leaf500,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to log: $e'), backgroundColor: AppColors.error500),
        );
      }
    }
  }
}

// ── Widgets ──────────────────────────────────────────────────────────────────

class _NutrientBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _NutrientBadge(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(value, style: AppTypography.numericMd.copyWith(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      const SizedBox(height: 4),
      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral400, fontSize: 10)),
    ],
  );
}
