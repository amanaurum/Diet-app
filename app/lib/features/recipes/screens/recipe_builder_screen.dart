import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../../meals/data/local_foods_db.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';

// ── Nutrition aggregation model ───────────────────────────────────────────────

class RecipeNutrition {
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double totalFiber;
  final int servings;

  const RecipeNutrition({
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalFiber,
    required this.servings,
  });

  RecipeNutrition perServing() => RecipeNutrition(
        totalCalories: servings > 0 ? totalCalories / servings : 0,
        totalProtein:  servings > 0 ? totalProtein  / servings : 0,
        totalCarbs:    servings > 0 ? totalCarbs    / servings : 0,
        totalFat:      servings > 0 ? totalFat      / servings : 0,
        totalFiber:    servings > 0 ? totalFiber    / servings : 0,
        servings: 1,
      );
}

// ── Local search providers (scoped to this route) ─────────────────────────────

final _ingredientQueryProvider = StateProvider.autoDispose<String>((ref) => '');

// Mirrors food_search_screen.dart pattern exactly.
final _ingredientSearchProvider =
    FutureProvider.autoDispose<List<_FoodSearchResult>>((ref) async {
  final query = ref.watch(_ingredientQueryProvider);
  if (query.isEmpty) return [];

  final supabase = ref.watch(supabaseProvider);
  final raw = await supabase
      .from('food_items')
      .select(
          'id, name, standard_serving_unit, standard_serving_size_g, '
          'calories_per_100g, protein_per_100g, carbs_per_100g, '
          'fat_per_100g, fiber_per_100g, calories_home_cooked')
      .ilike('name', '%$query%')
      .limit(30);

  return (raw as List)
      .cast<Map<String, dynamic>>()
      .map(_FoodSearchResult.fromJson)
      .toList();
});

// ── Lightweight search-result model (only fields we need) ────────────────────

class _FoodSearchResult {
  final String id;
  final String name;
  final String unit;
  final double servingSizeG;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double? caloriesHomeCooked;

  const _FoodSearchResult({
    required this.id,
    required this.name,
    required this.unit,
    required this.servingSizeG,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.fiberPer100g,
    this.caloriesHomeCooked,
  });

  factory _FoodSearchResult.fromJson(Map<String, dynamic> j) =>
      _FoodSearchResult(
        id:               j['id'] as String,
        name:             j['name'] as String,
        unit:             j['standard_serving_unit'] as String? ?? 'serving',
        servingSizeG:     (j['standard_serving_size_g'] as num? ?? 100).toDouble(),
        caloriesPer100g:  (j['calories_per_100g'] as num).toDouble(),
        proteinPer100g:   (j['protein_per_100g'] as num).toDouble(),
        carbsPer100g:     (j['carbs_per_100g'] as num).toDouble(),
        fatPer100g:       (j['fat_per_100g'] as num).toDouble(),
        fiberPer100g:     (j['fiber_per_100g'] as num? ?? 0).toDouble(),
        caloriesHomeCooked: j['calories_home_cooked'] != null
            ? (j['calories_home_cooked'] as num).toDouble()
            : null,
      );

  /// Calories per 1 standard serving.
  double get caloriesPerServing =>
      caloriesHomeCooked ?? (caloriesPer100g * servingSizeG / 100);

  double get proteinPerServing => proteinPer100g * servingSizeG / 100;
  double get carbsPerServing   => carbsPer100g   * servingSizeG / 100;
  double get fatPerServing     => fatPer100g     * servingSizeG / 100;
  double get fiberPerServing   => fiberPer100g   * servingSizeG / 100;
}

// ── Screen ────────────────────────────────────────────────────────────────────

class RecipeBuilderScreen extends ConsumerStatefulWidget {
  const RecipeBuilderScreen({super.key});

  @override
  ConsumerState<RecipeBuilderScreen> createState() =>
      _RecipeBuilderScreenState();
}

class _RecipeBuilderScreenState extends ConsumerState<RecipeBuilderScreen> {
  final _nameCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  int _servings = 2;
  final List<RecipeIngredient> _ingredients = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Computed live nutrition ───────────────────────────────────────────────

  double get _totalCalories =>
      _ingredients.fold(0, (s, i) => s + i.totalCalories);
  double get _totalProtein =>
      _ingredients.fold(0, (s, i) => s + i.totalProtein);
  double get _totalCarbs =>
      _ingredients.fold(0, (s, i) => s + i.totalCarbs);
  double get _totalFat =>
      _ingredients.fold(0, (s, i) => s + i.totalFat);
  double get _totalFiber =>
      _ingredients.fold(0, (s, i) => s + i.totalFiber);

  int    get _calPerServing =>
      _servings > 0 ? (_totalCalories / _servings).round() : 0;
  double get _protPerServing =>
      _servings > 0 ? _totalProtein  / _servings : 0;
  double get _carbPerServing =>
      _servings > 0 ? _totalCarbs    / _servings : 0;
  double get _fatPerServing  =>
      _servings > 0 ? _totalFat      / _servings : 0;
  double get _fibPerServing  =>
      _servings > 0 ? _totalFiber    / _servings : 0;

  /// Calculates total recipe nutrition by using already-stored per-unit values
  /// from each [RecipeIngredient]. If a future ingredient lacks stored macros
  /// (all zeros), falls back to fuzzy-matching [LocalFoodsDb] by name so the
  /// card still shows a sensible value when offline data is used.
  RecipeNutrition _calculateNutrition() {
    double calories = 0, protein = 0, carbs = 0, fat = 0, fiber = 0;

    for (final ingredient in _ingredients) {
      // Use stored per-unit macros scaled by quantity — accurate path.
      if (ingredient.caloriesPerUnit > 0) {
        calories += ingredient.totalCalories;
        protein  += ingredient.totalProtein;
        carbs    += ingredient.totalCarbs;
        fat      += ingredient.totalFat;
        fiber    += ingredient.totalFiber;
      } else {
        // Fallback: fuzzy-match ingredient name against local foods DB.
        final matches = LocalFoodsDb.search(ingredient.foodName.toLowerCase());
        if (matches.isNotEmpty) {
          final food = matches.first;
          // Quantity is in standard servings; servingSizeG gives us the gram weight.
          final quantityG = food.standardServingSizeG * ingredient.quantity;
          calories += food.caloriesPer100g * quantityG / 100;
          protein  += food.proteinPer100g  * quantityG / 100;
          carbs    += food.carbsPer100g    * quantityG / 100;
          fat      += food.fatPer100g      * quantityG / 100;
          fiber    += food.fiberPer100g    * quantityG / 100;
        }
      }
    }

    return RecipeNutrition(
      totalCalories: calories,
      totalProtein:  protein,
      totalCarbs:    carbs,
      totalFat:      fat,
      totalFiber:    fiber,
      servings:      _servings,
    );
  }

  // ── Ingredient sheet ──────────────────────────────────────────────────────

  void _openIngredientSearch() {
    HapticFeedback.selectionClick();
    // Reset query before opening.
    ref.read(_ingredientQueryProvider.notifier).state = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => UncontrolledProviderScope(
        // Share the parent container so our providers are accessible.
        container: ProviderScope.containerOf(context),
        child: _IngredientSearchSheet(
          onAdd: (ingredient) {
            setState(() => _ingredients.add(ingredient));
          },
        ),
      ),
    );
  }

  // ── Save ──────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a recipe name.')),
      );
      return;
    }
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one ingredient.')),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);

    try {
      await ref
          .read(recipeActionsProvider)
          .saveRecipe(name, _servings, List.unmodifiable(_ingredients));

      if (mounted) {
        unawaited(awardXP(ref, 'recipe_created', context: context));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$name" saved successfully!'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.leaf500,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save recipe. Please try again.')),
        );
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: AppColors.surface0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('New Recipe', style: AppTypography.headingMd),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.surface300),
        ),
      ),
      // We use a Stack so the sticky nutrition preview + save button sit on top.
      body: Stack(
        children: [
          // ── Scrollable content ────────────────────────────────────────────
          ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 220),
            children: [
              // ── Recipe name ───────────────────────────────────────────────
              const Text('Recipe Name', style: AppTypography.labelLg),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.bodyLg,
                decoration: InputDecoration(
                  hintText: 'e.g. Maa ki Dal, Palak Paneer',
                  hintStyle:
                      AppTypography.bodyLg.copyWith(color: AppColors.textDisabled),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: AppColors.surface400),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: AppColors.surface400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                        color: AppColors.neon500, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Servings stepper ──────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface200,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surface300),
                ),
                child: Row(
                  children: [
                    const Text('🍽️', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    const Text('Serves', style: AppTypography.labelLg),
                    const Spacer(),
                    _StepBtn(
                      icon: Icons.remove,
                      enabled: _servings > 1,
                      onTap: () => setState(() => _servings--),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$_servings',
                        style: AppTypography.numericMd,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 14),
                    _StepBtn(
                      icon: Icons.add,
                      enabled: _servings < 20,
                      onTap: () => setState(() => _servings++),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Ingredients section ───────────────────────────────────────
              Row(
                children: [
                  const Text('Ingredients', style: AppTypography.labelLg),
                  const Spacer(),
                  if (_ingredients.isNotEmpty)
                    Text(
                      '${_ingredients.length} added',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.textDisabled),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Add ingredient button
              GestureDetector(
                onTap: _openIngredientSearch,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.neon300,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_circle_outline_rounded,
                          color: AppColors.neon500, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Add Ingredient',
                        style: AppTypography.labelMd
                            .copyWith(color: AppColors.neon600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Ingredient list
              if (_ingredients.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'No ingredients added yet.\nTap "Add Ingredient" to begin.',
                      style: AppTypography.bodyMd
                          .copyWith(color: AppColors.textDisabled),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < _ingredients.length; i++)
                      _IngredientRow(
                        ingredient: _ingredients[i],
                        onRemove: () {
                          HapticFeedback.selectionClick();
                          setState(() => _ingredients.removeAt(i));
                        },
                      ),
                  ],
                ),

              // ── Live Nutrition Summary Card ───────────────────────────────
              if (_ingredients.isNotEmpty) ...[
                const SizedBox(height: 20),
                _NutritionSummaryCard(nutrition: _calculateNutrition()),
              ],
            ],
          ),

          // ── Sticky nutrition preview + save button ────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _StickyNutritionPanel(
              totalCalories:  _totalCalories.round(),
              calPerServing:  _calPerServing,
              protPerServing: _protPerServing,
              carbPerServing: _carbPerServing,
              fatPerServing:  _fatPerServing,
              fibPerServing:  _fibPerServing,
              servings:       _servings,
              isSaving:       _isSaving,
              onSave:         _save,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ingredient row (dismissible) ──────────────────────────────────────────────

class _IngredientRow extends StatelessWidget {
  final RecipeIngredient ingredient;
  final VoidCallback onRemove;

  const _IngredientRow({required this.ingredient, required this.onRemove});

  // Emoji by category heuristics on name keywords.
  String get _emoji {
    final n = ingredient.foodName.toLowerCase();
    if (n.contains('dal') || n.contains('lentil') || n.contains('rajma') ||
        n.contains('chana')) { return '🫘'; }
    if (n.contains('roti') || n.contains('chapati') || n.contains('paratha') ||
        n.contains('naan') || n.contains('bread')) { return '🫓'; }
    if (n.contains('rice') || n.contains('biryani') || n.contains('pulao')) { return '🍚'; }
    if (n.contains('paneer')) { return '🧀'; }
    if (n.contains('chicken') || n.contains('mutton') || n.contains('egg') ||
        n.contains('fish')) { return '🍗'; }
    if (n.contains('milk') || n.contains('curd') || n.contains('dahi') ||
        n.contains('ghee') || n.contains('butter')) { return '🥛'; }
    if (n.contains('potato') || n.contains('aloo')) { return '🥔'; }
    if (n.contains('tomato')) { return '🍅'; }
    if (n.contains('onion')) { return '🧅'; }
    if (n.contains('oil')) { return '🫙'; }
    return '🥘';
  }

  @override
  Widget build(BuildContext context) {
    final quantityStr = ingredient.quantity % 1 == 0
        ? ingredient.quantity.toInt().toString()
        : ingredient.quantity.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('${ingredient.foodItemId}_${ingredient.foodName}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onRemove(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: AppColors.error100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline_rounded,
              color: AppColors.error500, size: 20),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.surface200,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surface300),
          ),
          child: Row(
            children: [
              Text(_emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ingredient.foodName,
                        style: AppTypography.labelMd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(
                      '$quantityStr ${ingredient.unit}',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${ingredient.totalCalories.round()} kcal',
                    style: AppTypography.labelSm
                        .copyWith(color: AppColors.neon600),
                  ),
                  Text(
                    '${ingredient.totalProtein.toStringAsFixed(1)}g P',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.leaf500),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.drag_handle_rounded,
                  size: 16, color: AppColors.textDisabled),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Inline Nutrition Summary Card ────────────────────────────────────────────

/// A live-updating GlassCard showing total and per-serving macros.
/// Appears inside the scrollable ListView when at least one ingredient is added.
class _NutritionSummaryCard extends StatelessWidget {
  final RecipeNutrition nutrition;

  const _NutritionSummaryCard({required this.nutrition});

  @override
  Widget build(BuildContext context) {
    final perServing = nutrition.perServing();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface200,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neon300.withValues(alpha: 0.35)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Nutrition Summary', style: AppTypography.labelLg),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.neon500.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Per serving',
                  style: AppTypography.bodySm.copyWith(color: AppColors.neon600, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 2x2 macro grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _MacroChip(
                label: 'Calories',
                total: '${nutrition.totalCalories.round()} kcal',
                perServing: '${perServing.totalCalories.round()} kcal',
                color: AppColors.neon500,
                icon: Icons.local_fire_department_rounded,
              ),
              _MacroChip(
                label: 'Protein',
                total: '${nutrition.totalProtein.toStringAsFixed(1)}g',
                perServing: '${perServing.totalProtein.toStringAsFixed(1)}g',
                color: AppColors.leaf500,
                icon: Icons.fitness_center_rounded,
              ),
              _MacroChip(
                label: 'Carbs',
                total: '${nutrition.totalCarbs.toStringAsFixed(1)}g',
                perServing: '${perServing.totalCarbs.toStringAsFixed(1)}g',
                color: AppColors.info500,
                icon: Icons.grain_rounded,
              ),
              _MacroChip(
                label: 'Fat',
                total: '${nutrition.totalFat.toStringAsFixed(1)}g',
                perServing: '${perServing.totalFat.toStringAsFixed(1)}g',
                color: AppColors.turmeric500,
                icon: Icons.opacity_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Fiber row (full-width)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.spa_rounded, size: 14, color: Color(0xFF7C3AED)),
                const SizedBox(width: 6),
                Text('Fiber', style: AppTypography.bodySm.copyWith(color: const Color(0xFF7C3AED))),
                const Spacer(),
                Text(
                  '${nutrition.totalFiber.toStringAsFixed(1)}g total  ·  ${perServing.totalFiber.toStringAsFixed(1)}g / serving',
                  style: AppTypography.labelSm.copyWith(color: const Color(0xFF7C3AED)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String total;
  final String perServing;
  final Color color;
  final IconData icon;

  const _MacroChip({
    required this.label,
    required this.total,
    required this.perServing,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(perServing, style: AppTypography.labelSm.copyWith(color: color, fontSize: 12)),
                Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sticky nutrition panel ────────────────────────────────────────────────────

class _StickyNutritionPanel extends StatelessWidget {
  final int totalCalories;
  final int calPerServing;
  final double protPerServing;
  final double carbPerServing;
  final double fatPerServing;
  final double fibPerServing;
  final int servings;
  final bool isSaving;
  final VoidCallback onSave;

  const _StickyNutritionPanel({
    required this.totalCalories,
    required this.calPerServing,
    required this.protPerServing,
    required this.carbPerServing,
    required this.fatPerServing,
    required this.fibPerServing,
    required this.servings,
    required this.isSaving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface100,
        border: Border(top: BorderSide(color: AppColors.surface300)),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nutrition summary card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                // Total / per serving header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total calories',
                            style: AppTypography.bodySm
                                .copyWith(color: AppColors.textTertiary)),
                        Text('$totalCalories kcal',
                            style: AppTypography.numericMd
                                .copyWith(color: AppColors.neon600)),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: AppColors.neon200,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Per serving ($servings total)',
                            style: AppTypography.bodySm
                                .copyWith(color: AppColors.textTertiary)),
                        Text('$calPerServing kcal',
                            style: AppTypography.numericMd
                                .copyWith(color: AppColors.neon500)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Macro row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniMacro(
                        label: 'Protein',
                        value: '${protPerServing.toStringAsFixed(1)}g',
                        color: AppColors.leaf500),
                    _MiniMacro(
                        label: 'Carbs',
                        value: '${carbPerServing.toStringAsFixed(1)}g',
                        color: AppColors.info500),
                    _MiniMacro(
                        label: 'Fat',
                        value: '${fatPerServing.toStringAsFixed(1)}g',
                        color: AppColors.turmeric500),
                    _MiniMacro(
                        label: 'Fiber',
                        value: '${fibPerServing.toStringAsFixed(1)}g',
                        color: const Color(0xFF7C3AED)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Save button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: isSaving ? null : onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neon500,
                disabledBackgroundColor: AppColors.surface300,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                elevation: 0,
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.surface100,
                      ),
                    )
                  : const Text('Save Recipe', style: AppTypography.labelLg),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMacro extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMacro({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: AppTypography.labelMd.copyWith(color: color)),
          Text(label,
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.textTertiary)),
        ],
      );
}

// ── Ingredient search bottom sheet ────────────────────────────────────────────

class _IngredientSearchSheet extends ConsumerStatefulWidget {
  final ValueChanged<RecipeIngredient> onAdd;

  const _IngredientSearchSheet({required this.onAdd});

  @override
  ConsumerState<_IngredientSearchSheet> createState() =>
      _IngredientSearchSheetState();
}

class _IngredientSearchSheetState
    extends ConsumerState<_IngredientSearchSheet> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(_ingredientSearchProvider);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Add Ingredient',
                style: AppTypography.headingMd),
          ),
          const SizedBox(height: 12),
          // Search field
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              style: AppTypography.bodyMd,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textDisabled, size: 20),
                hintText: 'Search dal, roti, paneer...',
                hintStyle: AppTypography.bodyMd
                    .copyWith(color: AppColors.textDisabled),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.surface400),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.surface400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.neon500, width: 1.5),
                ),
              ),
              onChanged: (v) {
                ref.read(_ingredientQueryProvider.notifier).state =
                    v.trim();
              },
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.surface300),
          // Results
          Expanded(
            child: resultsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                    color: AppColors.neon500),
              ),
              error: (_, __) => const Center(
                child: Text('Search failed. Try again.',
                    style: AppTypography.bodyMd),
              ),
              data: (foods) {
                if (foods.isEmpty && _searchCtrl.text.isEmpty) {
                  return const _SearchHint();
                }
                if (foods.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔍',
                              style: TextStyle(fontSize: 40)),
                          const SizedBox(height: 12),
                          Text(
                            'No results for "${_searchCtrl.text}"',
                            style: AppTypography.headingMd,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try searching in English e.g. "dal", "roti"',
                            style: AppTypography.bodyMd.copyWith(
                                color: AppColors.textTertiary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: foods.length,
                  separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      indent: 64,
                      color: AppColors.surface300),
                  itemBuilder: (_, i) => _SearchResultRow(
                    food: foods[i],
                    onTap: () =>
                        _showQuantityPicker(context, foods[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showQuantityPicker(
      BuildContext context, _FoodSearchResult food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _QuantityPickerSheet(
        food: food,
        onAdd: (ingredient) {
          widget.onAdd(ingredient);
          // Close both sheets: quantity picker + search sheet.
          Navigator.of(context).pop(); // quantity picker
          Navigator.of(context).pop(); // ingredient search
        },
      ),
    );
  }
}

// ── Search hint (shown when query is empty) ───────────────────────────────────

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    const suggestions = [
      'Dal Tadka', 'Chapati', 'Idli', 'Paneer',
      'Curd', 'Rajma', 'Rice', 'Ghee', 'Chicken',
    ];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Popular ingredients',
              style: AppTypography.labelLg),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((s) {
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  // Handled by parent sheet's onChanged.
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.surface200,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.surface400),
                  ),
                  child: Text(s, style: AppTypography.labelMd),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Search result row ─────────────────────────────────────────────────────────

class _SearchResultRow extends StatelessWidget {
  final _FoodSearchResult food;
  final VoidCallback onTap;

  const _SearchResultRow({required this.food, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text('🥘', style: TextStyle(fontSize: 20)),
        ),
      ),
      title:
          Text(food.name, style: AppTypography.labelMd),
      subtitle: Text(
        '1 ${food.unit}',
        style: AppTypography.bodySm
            .copyWith(color: AppColors.textTertiary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${food.caloriesPerServing.round()} kcal',
            style: AppTypography.labelSm
                .copyWith(color: AppColors.neon600),
          ),
          Text(
            '${food.proteinPerServing.toStringAsFixed(1)}g P',
            style: AppTypography.bodySm
                .copyWith(color: AppColors.leaf500),
          ),
        ],
      ),
    );
  }
}

// ── Quantity picker sheet ─────────────────────────────────────────────────────

class _QuantityPickerSheet extends StatefulWidget {
  final _FoodSearchResult food;
  final ValueChanged<RecipeIngredient> onAdd;

  const _QuantityPickerSheet({
    required this.food,
    required this.onAdd,
  });

  @override
  State<_QuantityPickerSheet> createState() =>
      _QuantityPickerSheetState();
}

class _QuantityPickerSheetState
    extends State<_QuantityPickerSheet> {
  double _quantity = 1.0;

  double get _calories =>
      widget.food.caloriesPerServing * _quantity;
  double get _protein =>
      widget.food.proteinPerServing  * _quantity;
  double get _carbs =>
      widget.food.carbsPerServing    * _quantity;
  double get _fat =>
      widget.food.fatPerServing      * _quantity;
  double get _fiber =>
      widget.food.fiberPerServing    * _quantity;

  @override
  Widget build(BuildContext context) {
    final qStr = _quantity % 1 == 0
        ? _quantity.toInt().toString()
        : _quantity.toStringAsFixed(1);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(widget.food.name,
              style: AppTypography.headingMd),
          Text(
            '1 ${widget.food.unit} = '
            '${widget.food.caloriesPerServing.round()} kcal',
            style: AppTypography.bodySm
                .copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 24),

          // Quantity label + value
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quantity (servings)',
                  style: AppTypography.labelMd),
              Text(
                '$qStr ${widget.food.unit}',
                style: AppTypography.labelLg
                    .copyWith(color: AppColors.neon600),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Slider 0.5 → 10 in 0.5 steps
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.neon500,
              inactiveTrackColor: AppColors.neon200,
              thumbColor: AppColors.neon500,
              overlayColor:
                  AppColors.neon500.withValues(alpha: 0.15),
              valueIndicatorColor: AppColors.neon500,
              showValueIndicator: ShowValueIndicator.onDrag,
              valueIndicatorTextStyle: AppTypography.labelSm
                  .copyWith(color: Colors.white),
            ),
            child: Slider(
              min: 0.5,
              max: 10.0,
              divisions: 19, // (10 - 0.5) / 0.5 = 19 steps
              value: _quantity,
              label: qStr,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => _quantity = v);
              },
            ),
          ),
          const SizedBox(height: 4),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0.5', style: AppTypography.bodySm),
              Text('10', style: AppTypography.bodySm),
            ],
          ),
          const SizedBox(height: 20),

          // Nutrition preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NutCell(
                    label: 'kcal',
                    value: _calories.round().toString()),
                _NutCell(
                    label: 'protein',
                    value: '${_protein.toStringAsFixed(1)}g',
                    color: AppColors.leaf500),
                _NutCell(
                    label: 'carbs',
                    value: '${_carbs.toStringAsFixed(1)}g',
                    color: AppColors.info500),
                _NutCell(
                    label: 'fat',
                    value: '${_fat.toStringAsFixed(1)}g',
                    color: AppColors.turmeric500),
                _NutCell(
                    label: 'fiber',
                    value: '${_fiber.toStringAsFixed(1)}g',
                    color: const Color(0xFF7C3AED)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Add button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                widget.onAdd(
                  RecipeIngredient(
                    foodItemId:      widget.food.id,
                    foodName:        widget.food.name,
                    quantity:        _quantity,
                    unit:            widget.food.unit,
                    caloriesPerUnit: widget.food.caloriesPerServing.round(),
                    proteinPerUnit:  widget.food.proteinPerServing,
                    carbsPerUnit:    widget.food.carbsPerServing,
                    fatPerUnit:      widget.food.fatPerServing,
                    fiberPerUnit:    widget.food.fiberPerServing,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neon500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Add to Recipe',
                style: AppTypography.labelLg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NutCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _NutCell({
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTypography.numericMd.copyWith(
              fontSize: 14,
              color: color ?? AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: AppTypography.bodySm
                .copyWith(color: AppColors.textTertiary),
          ),
        ],
      );
}

// ── Shared stepper button ─────────────────────────────────────────────────────

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              onTap();
            }
          : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface100 : AppColors.surface300,
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? AppColors.neon300 : AppColors.surface400,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.neon500 : AppColors.textDisabled,
        ),
      ),
    );
  }
}
