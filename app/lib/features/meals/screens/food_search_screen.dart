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
    final resultsAsync = ref.watch(_searchResultsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search food (e.g. dal, roti, idli...)',
            hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.neutral300),
            border: InputBorder.none,
          ),
          style: AppTypography.bodyMd,
          onChanged: (v) {
            ref.read(_searchQueryProvider.notifier).state = v.trim();
          },
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: resultsAsync.when(
        data: (foods) {
          if (foods.isEmpty && _searchCtrl.text.isNotEmpty) {
            return _EmptyState(query: _searchCtrl.text);
          }
          if (foods.isEmpty && _searchCtrl.text.isEmpty) {
            return _SearchHints(
              onSearch: (q) {
                _searchCtrl.text = q;
                ref.read(_searchQueryProvider.notifier).state = q;
              },
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: foods.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 68, color: AppColors.neutral100),
            itemBuilder: (_, i) => _FoodRow(
              food: foods[i],
              onTap: () => _showPortionPicker(context, ref, foods[i]),
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.saffron500),
        ),
        error: (_, __) => Center(
          child: Text('Search failed. Try again.', style: AppTypography.bodyMd),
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
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: food.isVegetarian ? AppColors.leaf50 : AppColors.saffron50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            food.isVegetarian ? '🥦' : '🍗',
            style: const TextStyle(fontSize: 22),
          ),
        ),
      ),
      title: Text(food.name, style: AppTypography.labelMd),
      subtitle: Text(
        '${food.standardServingSizeG.toStringAsFixed(0)}${food.standardServingUnit} · ${food.region}',
        style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('$cal kcal', style: AppTypography.labelSm.copyWith(color: AppColors.saffron600)),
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
      'Dal Tadka', 'Chapati', 'Idli', 'Poha', 'Curd Rice',
      'Paneer', 'Rajma', 'Biryani', 'Upma', 'Sambar',
    ];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Popular Indian foods', style: AppTypography.headingMd),
          const SizedBox(height: 6),
          Text(
            'Tap to search',
            style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: popular.map((food) {
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSearch(food);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.neutral50,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.neutral200),
                  ),
                  child: Text(food, style: AppTypography.labelMd),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
