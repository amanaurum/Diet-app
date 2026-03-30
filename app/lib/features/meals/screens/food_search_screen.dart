import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../models/food_item.dart';
import '../data/dish_compositions.dart';

/// Search provider with debouncing.
final _searchQueryProvider = StateProvider<String>((ref) => '');

final _searchResultsProvider = FutureProvider.autoDispose<List<FoodItem>>((ref) async {
  final query = ref.watch(_searchQueryProvider);
  if (query.isEmpty) return [];
  final supabase = ref.watch(supabaseProvider);
  final results = await supabase
      .from('food_items')
      .select()
      .ilike('name', '%$query%')
      .limit(30);
  return (results as List).map((r) => FoodItem.fromJson(r as Map<String, dynamic>)).toList();
});

/// Synchronous composite dish lookup — no async needed, all data is local.
final _compositeResultsProvider = Provider.autoDispose<List<CompositeDish>>((ref) {
  final query = ref.watch(_searchQueryProvider);
  return DishCompositions.search(query);
});

class FoodSearchScreen extends ConsumerStatefulWidget {
  final String mealType;
  const FoodSearchScreen({super.key, required this.mealType});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync  = ref.watch(_searchResultsProvider);
    final compositeDishes = ref.watch(_compositeResultsProvider);

    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: AppColors.surface0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search food (e.g. pav bhaji, idli, dal...)',
            hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
            border: InputBorder.none,
          ),
          onChanged: (v) {
            ref.read(_searchQueryProvider.notifier).state = v.trim();
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.surface300),
        ),
      ),
      body: resultsAsync.when(
        data: (foods) {
          final hasQuery   = _searchCtrl.text.isNotEmpty;
          final hasResults = foods.isNotEmpty || compositeDishes.isNotEmpty;

          if (!hasQuery) {
            return _SearchHints(
              onSearch: (q) {
                _searchCtrl.text = q;
                ref.read(_searchQueryProvider.notifier).state = q;
              },
            );
          }
          if (!hasResults) {
            return _EmptyState(query: _searchCtrl.text);
          }

          return CustomScrollView(
            slivers: [
              // ── Composite dishes (local, instant) ─────────────────────────
              if (compositeDishes.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        const Text('🍽️', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text('Composite Dishes',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.neon500,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.neon500.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('BREAKS DOWN',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.neon500, fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _CompositeDishCard(
                      dish: compositeDishes[i],
                      onTap: () => _showCompositePicker(context, ref, compositeDishes[i]),
                    ),
                    childCount: compositeDishes.length,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Divider(height: 24, indent: 20, endIndent: 20,
                    color: AppColors.surface300),
                ),
              ],

              // ── Regular food items (from Supabase) ────────────────────────
              if (foods.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text('Individual foods',
                      style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _FoodRow(
                      food: foods[i],
                      onTap: () => _showPortionPicker(context, ref, foods[i]),
                    ),
                    childCount: foods.length,
                  ),
                ),
              ],
            ],
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(color: AppColors.neon500),
        ),
        error: (_, __) => Center(
          child: Text('Search failed. Try again.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
        ),
      ),
    );
  }

  void _showPortionPicker(BuildContext context, WidgetRef ref, FoodItem food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _PortionPicker(
        food: food,
        mealType: widget.mealType,
        onLog: (quantity, style) => _logFood(context, ref, food, quantity, style),
      ),
    );
  }

  Future<void> _logFood(
    BuildContext context,
    WidgetRef ref,
    FoodItem food,
    double quantity,
    String style,
  ) async {
    HapticFeedback.lightImpact();
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    final nutrition = food.nutritionFor(quantity, style);
    final supabase = ref.read(supabaseProvider);
    await supabase.from('meal_logs').insert({
      'user_id':      authUser.id,
      'meal_type':    widget.mealType,
      'food_name':    food.name,
      'food_item_id': food.id,
      'quantity':     quantity,
      'unit':         food.standardServingUnit,
      'calories':     nutrition.calories.round(),
      'protein_g':    nutrition.proteinG,
      'carbs_g':      nutrition.carbsG,
      'fat_g':        nutrition.fatG,
      'fiber_g':      nutrition.fiberG,
      'cooking_style': style,
      'logged_at':    DateTime.now().toUtc().toIso8601String(),
    });
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      Navigator.pop(context); // close bottom sheet
      context.go(AppRoutes.home);
    }
  }

  void _showCompositePicker(BuildContext context, WidgetRef ref, CompositeDish dish) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CompositePicker(
        dish: dish,
        mealType: widget.mealType,
        onLogAll: (quantities) => _logComposite(context, ref, dish, quantities),
      ),
    );
  }

  Future<void> _logComposite(
    BuildContext context,
    WidgetRef ref,
    CompositeDish dish,
    List<double> quantities,
  ) async {
    HapticFeedback.lightImpact();
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    final supabase = ref.read(supabaseProvider);
    final now = DateTime.now().toUtc().toIso8601String();

    // Batch insert — all components in one network call
    final rows = <Map<String, dynamic>>[];
    for (int i = 0; i < dish.components.length; i++) {
      final c   = dish.components[i];
      final qty = quantities[i];
      if (qty <= 0) continue;
      rows.add({
        'user_id':       authUser.id,
        'meal_type':     widget.mealType,
        'food_name':     c.name,
        'quantity':      qty,
        'unit':          c.unit,
        'calories':      (c.kcalPerUnit * qty).round(),
        'protein_g':     c.proteinG * qty,
        'carbs_g':       c.carbsG   * qty,
        'fat_g':         c.fatG     * qty,
        'fiber_g':       0.0,
        'cooking_style': 'home_cooked',
        'logged_at':     now,
        'parent_dish':   dish.name,
      });
    }
    if (rows.isNotEmpty) {
      await supabase.from('meal_logs').insert(rows);
    }
    ref.invalidate(dailySummaryProvider);
    if (context.mounted) {
      Navigator.pop(context);
      context.go(AppRoutes.home);
    }
  }
}

// ── Food Row ──────────────────────────────────────────────────────────────────

class _FoodRow extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onTap;

  const _FoodRow({required this.food, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cal = food.caloriesPerServing('home_cooked').round();

    return ListTile(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: food.isVegetarian
              ? AppColors.leaf500.withValues(alpha: 0.1)
              : AppColors.saffron500.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            food.isVegetarian ? '🥦' : '🍗',
            style: const TextStyle(fontSize: 22),
          ),
        ),
      ),
      title: Text(food.name, style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
      subtitle: Text(
        '${food.standardServingSizeG.toStringAsFixed(0)}${food.standardServingUnit} · ${food.region}',
        style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('$cal kcal', style: AppTypography.labelSm.copyWith(color: AppColors.neon500)),
          Text(
            '${food.proteinPer100g.toStringAsFixed(1)}g protein',
            style: AppTypography.bodySm.copyWith(color: AppColors.leaf500),
          ),
        ],
      ),
    );
  }
}

// ── Portion Picker Bottom Sheet ───────────────────────────────────────────────

class _PortionPicker extends StatefulWidget {
  final FoodItem food;
  final String mealType;
  final Function(double quantity, String style) onLog;

  const _PortionPicker({
    required this.food,
    required this.mealType,
    required this.onLog,
  });

  @override
  State<_PortionPicker> createState() => _PortionPickerState();
}

class _PortionPickerState extends State<_PortionPicker> {
  double _quantity = 1.0;
  String _style = 'home_cooked';
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final nutrition = widget.food.nutritionFor(_quantity, _style);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          Text(widget.food.name, style: AppTypography.headingMd),
          const SizedBox(height: 4),
          Text(
            'per ${widget.food.standardServingSizeG.toStringAsFixed(0)}${widget.food.standardServingUnit}',
            style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 24),
          // Quantity
          Row(
            children: [
              Text('Quantity', style: AppTypography.labelMd),
              const Spacer(),
              _CountBtn(
                icon: Icons.remove,
                onTap: _quantity > 0.5 ? () => setState(() => _quantity -= 0.5) : null,
              ),
              const SizedBox(width: 16),
              Text(
                _quantity.toStringAsFixed(_quantity % 1 == 0 ? 0 : 1),
                style: AppTypography.numericMd.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 16),
              _CountBtn(
                icon: Icons.add,
                onTap: _quantity < 10 ? () => setState(() => _quantity += 0.5) : null,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Style toggle
          Row(
            children: [
              _StyleChip(
                label: '🏠 Home cooked',
                isSelected: _style == 'home_cooked',
                onTap: () => setState(() => _style = 'home_cooked'),
              ),
              const SizedBox(width: 10),
              _StyleChip(
                label: '🍽️ Restaurant',
                isSelected: _style == 'restaurant',
                onTap: () => setState(() => _style = 'restaurant'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Nutrition preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.saffron50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniNutrition(label: 'kcal', value: nutrition.calories.toStringAsFixed(0)),
                _MiniNutrition(label: 'protein', value: '${nutrition.proteinG.toStringAsFixed(1)}g'),
                _MiniNutrition(label: 'carbs', value: '${nutrition.carbsG.toStringAsFixed(1)}g'),
                _MiniNutrition(label: 'fat', value: '${nutrition.fatG.toStringAsFixed(1)}g'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      setState(() => _isSaving = true);
                      await widget.onLog(_quantity, _style);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.saffron500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text('Add to ${widget.mealType.replaceAll("_", " ")}', style: AppTypography.labelLg),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _CountBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _CountBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: onTap == null ? AppColors.neutral100 : AppColors.saffron50,
          shape: BoxShape.circle,
          border: Border.all(color: onTap == null ? AppColors.neutral200 : AppColors.saffron300),
        ),
        child: Icon(
          icon,
          color: onTap == null ? AppColors.neutral300 : AppColors.saffron500,
          size: 18,
        ),
      ),
    );
  }
}

class _StyleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StyleChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffron500.withValues(alpha: 0.1) : AppColors.neutral50,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.saffron500 : AppColors.neutral200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isSelected ? AppColors.saffron600 : AppColors.neutral700,
          ),
        ),
      ),
    );
  }
}

class _MiniNutrition extends StatelessWidget {
  final String label;
  final String value;
  const _MiniNutrition({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: AppTypography.numericMd.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
        ],
      );
}

// ── Composite Dish Card ───────────────────────────────────────────────────────

class _CompositeDishCard extends StatelessWidget {
  final CompositeDish dish;
  final VoidCallback onTap;
  const _CompositeDishCard({required this.dish, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.neon500.withValues(alpha: 0.2), width: 1),
        ),
        child: Row(
          children: [
            // Emoji icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.neon500.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(dish.emoji, style: const TextStyle(fontSize: 22))),
            ),
            const SizedBox(width: 12),

            // Name + breakdown
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(dish.name, style: AppTypography.labelMd.copyWith(
                        color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.neon500.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(dish.isVegetarian ? '🌱 Veg' : '🍗 Non-veg',
                          style: AppTypography.labelSm.copyWith(fontSize: 9,
                            color: dish.isVegetarian ? AppColors.leaf500 : AppColors.saffron500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Component breakdown line
                  Text(
                    dish.compositionSummary,
                    style: AppTypography.bodySm.copyWith(color: AppColors.neon500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(dish.region,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Total kcal
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${dish.totalKcal}',
                  style: AppTypography.numericMd.copyWith(
                    color: AppColors.neon500, fontWeight: FontWeight.w700, fontSize: 16)),
                Text('kcal', style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Composite Picker Bottom Sheet ─────────────────────────────────────────────

class _CompositePicker extends StatefulWidget {
  final CompositeDish dish;
  final String mealType;
  final Function(List<double> quantities) onLogAll;

  const _CompositePicker({
    required this.dish,
    required this.mealType,
    required this.onLogAll,
  });

  @override
  State<_CompositePicker> createState() => _CompositePickerState();
}

class _CompositePickerState extends State<_CompositePicker> {
  late List<double> _quantities;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _quantities = widget.dish.components.map((c) => c.defaultQty).toList();
  }

  int get _totalKcal {
    double total = 0;
    for (int i = 0; i < widget.dish.components.length; i++) {
      total += widget.dish.components[i].kcalPerUnit * _quantities[i];
    }
    return total.round();
  }

  double get _totalProtein {
    double total = 0;
    for (int i = 0; i < widget.dish.components.length; i++) {
      total += widget.dish.components[i].proteinG * _quantities[i];
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 20, right: 20, top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Text(widget.dish.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.dish.name,
                      style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary)),
                    Text('Adjust quantities for each component',
                      style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Component rows
          ...List.generate(widget.dish.components.length, (i) {
            final c = widget.dish.components[i];
            final qty = _quantities[i];
            final itemKcal = (c.kcalPerUnit * qty).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surface300, width: 0.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name,
                            style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
                          Text('$itemKcal kcal · ${c.proteinG * qty > 0 ? (c.proteinG * qty).toStringAsFixed(1) : '0'}g protein',
                            style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                        ],
                      ),
                    ),
                    // Quantity stepper
                    _SmallCountBtn(
                      icon: Icons.remove,
                      enabled: qty > 0,
                      onTap: () => setState(() => _quantities[i] = (qty - (qty > 1 ? 1 : 0.5)).clamp(0, 99)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        qty % 1 == 0 ? qty.toInt().toString() : qty.toStringAsFixed(1),
                        style: AppTypography.numericMd.copyWith(
                          color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    _SmallCountBtn(
                      icon: Icons.add,
                      enabled: qty < 20,
                      onTap: () => setState(() => _quantities[i] = qty + (qty >= 1 ? 1 : 0.5)),
                    ),
                    const SizedBox(width: 6),
                    Text(c.unit,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            );
          }),

          // Total summary bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.neon500.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.neon500.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TotalCell(label: 'Total kcal', value: '$_totalKcal'),
                _TotalCell(label: 'Protein', value: '${_totalProtein.toStringAsFixed(1)}g'),
                _TotalCell(label: 'Components', value: '${widget.dish.components.length}'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Log button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSaving ? null : () async {
                setState(() => _isSaving = true);
                await widget.onLogAll(_quantities);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neon500,
                foregroundColor: AppColors.surface0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text(
                      'Log all to ${widget.mealType.replaceAll("_", " ")}',
                      style: AppTypography.labelLg.copyWith(color: AppColors.surface0),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallCountBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  const _SmallCountBtn({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? () { HapticFeedback.selectionClick(); onTap(); } : null,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface300 : AppColors.surface200,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
          size: 14,
          color: enabled ? AppColors.textPrimary : AppColors.textTertiary),
      ),
    );
  }
}

class _TotalCell extends StatelessWidget {
  final String label;
  final String value;
  const _TotalCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: AppTypography.numericMd.copyWith(
        color: AppColors.neon500, fontWeight: FontWeight.w700, fontSize: 16)),
      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
    ],
  );
}

class _EmptyState extends StatelessWidget {
  final String query;
  const _EmptyState({required this.query});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                'No results for "$query"',
                style: AppTypography.headingMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Try searching in English (e.g. "dal", "chapati", "poha")',
                style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class _SearchHints extends StatelessWidget {
  final ValueChanged<String> onSearch;
  const _SearchHints({required this.onSearch});

  @override
  Widget build(BuildContext context) {
    const popular = [
      'Pav Bhaji', 'Masala Dosa', 'Chole Bhature', 'Idli Sambar',
      'Dal Roti', 'Aloo Paratha', 'Vada Pav', 'Rajma Chawal',
      'Dal Tadka', 'Paneer', 'Biryani', 'Poha',
    ];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Popular dishes', style: AppTypography.headingMd.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(
            'Composite dishes break down into components automatically',
            style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: popular.map((food) {
              final isComposite = DishCompositions.search(food).isNotEmpty;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSearch(food);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isComposite
                        ? AppColors.neon500.withValues(alpha: 0.08)
                        : AppColors.surface100,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isComposite ? AppColors.neon500.withValues(alpha: 0.3) : AppColors.surface300,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isComposite) ...[
                        Text('🍽️', style: const TextStyle(fontSize: 11)),
                        const SizedBox(width: 4),
                      ],
                      Text(food, style: AppTypography.labelMd.copyWith(
                        color: isComposite ? AppColors.neon500 : AppColors.textSecondary,
                      )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
