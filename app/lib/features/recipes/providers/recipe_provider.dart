import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../models/recipe.dart';

// ── Recipes list ─────────────────────────────────────────────────────────────

/// Fetches all recipes owned by the current user, newest first.
/// Auto-disposes so the list is always fresh when the screen opens.
final recipesProvider = FutureProvider.autoDispose<List<Recipe>>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return [];

  final supabase = ref.watch(supabaseProvider);

  final data = await supabase
      .from('recipes')
      .select()
      .eq('user_id', authUser.id)
      .order('created_at', ascending: false);

  return (data as List)
      .cast<Map<String, dynamic>>()
      .map(Recipe.fromJson)
      .toList();
});

// ── Recipe actions ────────────────────────────────────────────────────────────

class RecipeActions {
  final Ref _ref;
  const RecipeActions(this._ref);

  /// Persists a new recipe to Supabase `recipes` table and returns the saved
  /// [Recipe] with the server-assigned id and created_at.
  Future<Recipe> saveRecipe(
    String name,
    int servings,
    List<RecipeIngredient> ingredients,
  ) async {
    final authUser = _ref.read(authProvider).value;
    if (authUser == null) throw Exception('Not authenticated');

    final recipe = Recipe.fromIngredients(
      name:        name.trim(),
      servings:    servings,
      ingredients: ingredients,
    );

    final supabase = _ref.read(supabaseProvider);
    final inserted = await supabase
        .from('recipes')
        .insert({
          'user_id':             authUser.id,
          ...recipe.toJson(),
        })
        .select()
        .single();

    // Invalidate the list so the new recipe appears immediately.
    _ref.invalidate(recipesProvider);

    return Recipe.fromJson(inserted);
  }

  /// Logs a given number of [servingsToLog] of [recipeId] as a meal entry.
  /// Writes directly to the existing `meal_logs` table so the home summary
  /// picks up the entry without any additional infrastructure.
  Future<void> logRecipe(
    String recipeId,
    String mealType,
    double servingsToLog,
    Recipe recipe,
  ) async {
    final authUser = _ref.read(authProvider).value;
    if (authUser == null) throw Exception('Not authenticated');

    final supabase = _ref.read(supabaseProvider);

    await supabase.from('meal_logs').insert({
      'user_id':        authUser.id,
      'meal_type':      mealType,
      'food_name':      recipe.name,
      'food_item_id':   null,              // recipe log has no single food_item
      'recipe_id':      recipeId,
      'quantity':       servingsToLog,
      'unit':           'serving',
      'calories':       (recipe.caloriesPerServing * servingsToLog).round(),
      'protein_g':      recipe.proteinPerServing  * servingsToLog,
      'carbs_g':        recipe.carbsPerServing    * servingsToLog,
      'fat_g':          recipe.fatPerServing      * servingsToLog,
      'fiber_g':        recipe.fiberPerServing    * servingsToLog,
      'cooking_style':  'home_cooked',
      'logged_at':      DateTime.now().toUtc().toIso8601String(),
    });

    _ref.invalidate(dailySummaryProvider);
  }

  /// Permanently removes a recipe row from Supabase.
  Future<void> deleteRecipe(String recipeId) async {
    final supabase = _ref.read(supabaseProvider);
    await supabase.from('recipes').delete().eq('id', recipeId);
    _ref.invalidate(recipesProvider);
  }
}

final recipeActionsProvider = Provider<RecipeActions>((ref) => RecipeActions(ref));
