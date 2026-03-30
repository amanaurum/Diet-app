import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import 'recipe_builder_screen.dart';

// ── Meal-type options ─────────────────────────────────────────────────────────

const _mealTypes = [
  'breakfast',
  'lunch',
  'dinner',
  'morning_snack',
  'evening_snack',
];

String _mealTypeLabel(String t) =>
    t.replaceAll('_', ' ').split(' ').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');

// ── Screen ────────────────────────────────────────────────────────────────────

class RecipeListScreen extends ConsumerWidget {
  const RecipeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipesAsync = ref.watch(recipesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('My Recipes', style: AppTypography.headingMd),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.saffron500,
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () async {
          HapticFeedback.lightImpact();
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RecipeBuilderScreen()),
          );
          // The recipesProvider is auto-disposed + invalidated after save,
          // so rebuilding the watch above is enough to refresh.
          ref.invalidate(recipesProvider);
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: recipesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.saffron500),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not load recipes. Please try again.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (recipes) {
          if (recipes.isEmpty) return const _EmptyState();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: recipes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _RecipeCard(
              recipe: recipes[i],
              onTap: () => _showRecipeDetail(context, ref, recipes[i]),
              onDismissed: () => _confirmDelete(context, ref, recipes[i]),
            ),
          );
        },
      ),
    );
  }

  // ── Detail bottom sheet ───────────────────────────────────────────────────

  void _showRecipeDetail(BuildContext context, WidgetRef ref, Recipe recipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _RecipeDetailSheet(recipe: recipe, ref: ref),
    );
  }

  // ── Delete confirmation ───────────────────────────────────────────────────

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete recipe?', style: AppTypography.headingMd),
        content: Text(
          'Are you sure you want to delete "${recipe.name}"? This cannot be undone.',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppTypography.labelMd.copyWith(color: AppColors.neutral500)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete',
                style: AppTypography.labelMd.copyWith(color: AppColors.error500)),
          ),
        ],
      ),
    );

    if (confirmed == true && recipe.id != null) {
      HapticFeedback.mediumImpact();
      try {
        await ref.read(recipeActionsProvider).deleteRecipe(recipe.id!);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not delete recipe. Try again.')),
          );
        }
        // Re-invalidate to restore the item in the list.
        ref.invalidate(recipesProvider);
      }
    } else {
      // User cancelled — rebuild list to restore the swiped item.
      ref.invalidate(recipesProvider);
    }
  }
}

// ── Recipe card ───────────────────────────────────────────────────────────────

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  const _RecipeCard({
    required this.recipe,
    required this.onTap,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(recipe.id ?? recipe.name),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: AppColors.error500, size: 24),
      ),
      confirmDismiss: (_) async {
        onDismissed();
        return false; // We handle deletion ourselves in the dialog.
      },
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neutral100),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title row
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.saffron50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('🍲', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(recipe.name, style: AppTypography.labelLg),
                        const SizedBox(height: 2),
                        Text(
                          '${recipe.servings} ${recipe.servings == 1 ? 'serving' : 'servings'} · '
                          '${recipe.caloriesPerServing.round()} kcal / serving',
                          style: AppTypography.bodySm
                              .copyWith(color: AppColors.neutral500),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.neutral300, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              // Macro chips row
              Row(
                children: [
                  _MacroChip(
                    label: 'P',
                    value: '${recipe.proteinPerServing.toStringAsFixed(1)}g',
                    color: AppColors.leaf500,
                    bg: AppColors.leaf100,
                  ),
                  const SizedBox(width: 6),
                  _MacroChip(
                    label: 'C',
                    value: '${recipe.carbsPerServing.toStringAsFixed(1)}g',
                    color: AppColors.info500,
                    bg: AppColors.info100,
                  ),
                  const SizedBox(width: 6),
                  _MacroChip(
                    label: 'F',
                    value: '${recipe.fatPerServing.toStringAsFixed(1)}g',
                    color: AppColors.turmeric500,
                    bg: AppColors.turmeric100,
                  ),
                  const SizedBox(width: 6),
                  _MacroChip(
                    label: 'Fi',
                    value: '${recipe.fiberPerServing.toStringAsFixed(1)}g',
                    color: const Color(0xFF7C3AED),
                    bg: const Color(0xFFF5F3FF),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Macro chip ────────────────────────────────────────────────────────────────

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _MacroChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: AppTypography.labelSm.copyWith(color: color),
            ),
            TextSpan(
              text: value,
              style: AppTypography.labelSm
                  .copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🍲', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 20),
            const Text(
              'No recipes yet',
              style: AppTypography.headingMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first Indian recipe!\nTap the + button to get started.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Recipe detail bottom sheet ────────────────────────────────────────────────

class _RecipeDetailSheet extends StatefulWidget {
  final Recipe recipe;
  final WidgetRef ref;

  const _RecipeDetailSheet({required this.recipe, required this.ref});

  @override
  State<_RecipeDetailSheet> createState() => _RecipeDetailSheetState();
}

class _RecipeDetailSheetState extends State<_RecipeDetailSheet> {
  double _servingsToLog = 1.0;
  String _selectedMealType = 'lunch';
  bool _isLogging = false;

  Recipe get recipe => widget.recipe;

  @override
  Widget build(BuildContext context) {
    final logCalories =
        (recipe.caloriesPerServing * _servingsToLog).round();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 20,
        right: 20,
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
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.saffron50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('🍲', style: TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name, style: AppTypography.headingMd),
                    Text(
                      '${recipe.servings} ${recipe.servings == 1 ? 'serving' : 'servings'} total',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.neutral500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Per-serving nutrition summary card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.saffron50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NutritionCell(
                    label: 'kcal',
                    value: recipe.caloriesPerServing.round().toString()),
                _NutritionCell(
                    label: 'protein',
                    value: '${recipe.proteinPerServing.toStringAsFixed(1)}g',
                    color: AppColors.leaf500),
                _NutritionCell(
                    label: 'carbs',
                    value: '${recipe.carbsPerServing.toStringAsFixed(1)}g',
                    color: AppColors.info500),
                _NutritionCell(
                    label: 'fat',
                    value: '${recipe.fatPerServing.toStringAsFixed(1)}g',
                    color: AppColors.turmeric500),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Ingredients list
          const Text('Ingredients', style: AppTypography.labelLg),
          const SizedBox(height: 8),
          ...recipe.ingredients.map(
            (ing) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.saffron400,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${ing.foodName}  ×  ${ing.quantity % 1 == 0 ? ing.quantity.toInt() : ing.quantity.toStringAsFixed(1)} ${ing.unit}',
                      style: AppTypography.bodyMd,
                    ),
                  ),
                  Text(
                    '${ing.totalCalories.round()} kcal',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Log section divider
          const Divider(color: AppColors.neutral100),
          const SizedBox(height: 12),
          const Text('Log this recipe', style: AppTypography.labelLg),
          const SizedBox(height: 12),

          // Servings picker
          Row(
            children: [
              const Text('Servings', style: AppTypography.labelMd),
              const Spacer(),
              _StepperBtn(
                icon: Icons.remove,
                enabled: _servingsToLog > 0.5,
                onTap: () => setState(() => _servingsToLog -= 0.5),
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 36,
                child: Text(
                  _servingsToLog.toStringAsFixed(
                      _servingsToLog % 1 == 0 ? 0 : 1),
                  style: AppTypography.numericMd,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 14),
              _StepperBtn(
                icon: Icons.add,
                enabled: _servingsToLog < 5,
                onTap: () => setState(() => _servingsToLog += 0.5),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Meal type dropdown
          DropdownButtonFormField<String>(
            initialValue: _selectedMealType,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.neutral200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.neutral200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.saffron500, width: 1.5),
              ),
            ),
            items: _mealTypes
                .map((t) => DropdownMenuItem(
                      value: t,
                      child: Text(_mealTypeLabel(t),
                          style: AppTypography.bodyMd),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedMealType = v);
            },
          ),
          const SizedBox(height: 16),

          // Log calories preview
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.leaf50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total calories to log',
                    style: AppTypography.labelMd
                        .copyWith(color: AppColors.leaf600)),
                Text('$logCalories kcal',
                    style: AppTypography.labelLg
                        .copyWith(color: AppColors.leaf500)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Log button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLogging ? null : _handleLog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.saffron500,
                disabledBackgroundColor: AppColors.neutral100,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                elevation: 0,
              ),
              child: _isLogging
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Log to ${_mealTypeLabel(_selectedMealType)}',
                      style: AppTypography.labelLg,
                    ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _handleLog() async {
    if (recipe.id == null) return;
    HapticFeedback.lightImpact();
    setState(() => _isLogging = true);
    try {
      await widget.ref.read(recipeActionsProvider).logRecipe(
            recipe.id!,
            _selectedMealType,
            _servingsToLog,
            recipe,
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${recipe.name} logged to ${_mealTypeLabel(_selectedMealType)}',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.leaf500,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLogging = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not log recipe. Try again.')),
        );
      }
    }
  }
}

// ── Nutrition cell ────────────────────────────────────────────────────────────

class _NutritionCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _NutritionCell({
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
              fontSize: 15,
              color: color ?? AppColors.neutral900,
            ),
          ),
          Text(label,
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.neutral500)),
        ],
      );
}

// ── Stepper button ────────────────────────────────────────────────────────────

class _StepperBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperBtn({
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
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? AppColors.saffron50 : AppColors.neutral100,
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? AppColors.saffron300 : AppColors.neutral200,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.saffron500 : AppColors.neutral300,
        ),
      ),
    );
  }
}
