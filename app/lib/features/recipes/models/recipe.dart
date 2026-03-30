/// Models for the Recipe Builder feature.
/// A Recipe is a user-defined collection of food items (ingredients) with
/// a fixed serving count.  All per-serving nutrition values are pre-computed
/// on write and stored in Supabase so list screens never need to re-aggregate.
library;

// ── RecipeIngredient ─────────────────────────────────────────────────────────

class RecipeIngredient {
  final String foodItemId;
  final String foodName;

  /// Quantity expressed in standard servings (1.0 = 1 standard serving of this food).
  final double quantity;

  /// Human-readable unit matching the food item's standardServingUnit
  /// e.g. "katori", "roti", "piece", "g".
  final String unit;

  // Nutrition values are stored per 1 standard serving of this food so we can
  // recompute the recipe totals without an additional DB round-trip.
  final int caloriesPerUnit;
  final double proteinPerUnit;
  final double carbsPerUnit;
  final double fatPerUnit;
  final double fiberPerUnit;

  const RecipeIngredient({
    required this.foodItemId,
    required this.foodName,
    required this.quantity,
    required this.unit,
    required this.caloriesPerUnit,
    required this.proteinPerUnit,
    required this.carbsPerUnit,
    required this.fatPerUnit,
    required this.fiberPerUnit,
  });

  // ── Computed totals for this ingredient line ──────────────────────────────

  double get totalCalories  => caloriesPerUnit * quantity;
  double get totalProtein   => proteinPerUnit  * quantity;
  double get totalCarbs     => carbsPerUnit    * quantity;
  double get totalFat       => fatPerUnit      * quantity;
  double get totalFiber     => fiberPerUnit    * quantity;

  // ── Serialisation ─────────────────────────────────────────────────────────

  factory RecipeIngredient.fromJson(Map<String, dynamic> j) => RecipeIngredient(
    foodItemId:      j['food_item_id'] as String,
    foodName:        j['food_name']    as String,
    quantity:        (j['quantity'] as num).toDouble(),
    unit:            j['unit']         as String,
    caloriesPerUnit: (j['calories_per_unit'] as num).round(),
    proteinPerUnit:  (j['protein_per_unit']  as num).toDouble(),
    carbsPerUnit:    (j['carbs_per_unit']    as num).toDouble(),
    fatPerUnit:      (j['fat_per_unit']      as num).toDouble(),
    fiberPerUnit:    (j['fiber_per_unit']    as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'food_item_id':      foodItemId,
    'food_name':         foodName,
    'quantity':          quantity,
    'unit':              unit,
    'calories_per_unit': caloriesPerUnit,
    'protein_per_unit':  proteinPerUnit,
    'carbs_per_unit':    carbsPerUnit,
    'fat_per_unit':      fatPerUnit,
    'fiber_per_unit':    fiberPerUnit,
  };

  RecipeIngredient copyWith({
    String? foodItemId,
    String? foodName,
    double? quantity,
    String? unit,
    int? caloriesPerUnit,
    double? proteinPerUnit,
    double? carbsPerUnit,
    double? fatPerUnit,
    double? fiberPerUnit,
  }) =>
      RecipeIngredient(
        foodItemId:      foodItemId      ?? this.foodItemId,
        foodName:        foodName        ?? this.foodName,
        quantity:        quantity        ?? this.quantity,
        unit:            unit            ?? this.unit,
        caloriesPerUnit: caloriesPerUnit ?? this.caloriesPerUnit,
        proteinPerUnit:  proteinPerUnit  ?? this.proteinPerUnit,
        carbsPerUnit:    carbsPerUnit    ?? this.carbsPerUnit,
        fatPerUnit:      fatPerUnit      ?? this.fatPerUnit,
        fiberPerUnit:    fiberPerUnit    ?? this.fiberPerUnit,
      );
}

// ── Recipe ───────────────────────────────────────────────────────────────────

class Recipe {
  final String? id;
  final String name;

  /// Number of people / portions this recipe yields.
  final int servings;

  final List<RecipeIngredient> ingredients;

  // Per-serving aggregates (stored in DB for fast retrieval).
  final double caloriesPerServing;
  final double proteinPerServing;
  final double carbsPerServing;
  final double fatPerServing;
  final double fiberPerServing;

  final DateTime? createdAt;

  const Recipe({
    this.id,
    required this.name,
    required this.servings,
    required this.ingredients,
    required this.caloriesPerServing,
    required this.proteinPerServing,
    required this.carbsPerServing,
    required this.fatPerServing,
    required this.fiberPerServing,
    this.createdAt,
  });

  // ── Computed whole-recipe totals ──────────────────────────────────────────

  double get totalCalories => caloriesPerServing * servings;
  double get totalProtein  => proteinPerServing  * servings;
  double get totalCarbs    => carbsPerServing    * servings;
  double get totalFat      => fatPerServing      * servings;
  double get totalFiber    => fiberPerServing    * servings;

  // ── Factory constructor that derives per-serving values from ingredients ──

  factory Recipe.fromIngredients({
    String? id,
    required String name,
    required int servings,
    required List<RecipeIngredient> ingredients,
    DateTime? createdAt,
  }) {
    final safeServings = servings < 1 ? 1 : servings;
    final totalCal     = ingredients.fold<double>(0, (s, i) => s + i.totalCalories);
    final totalProt    = ingredients.fold<double>(0, (s, i) => s + i.totalProtein);
    final totalCarb    = ingredients.fold<double>(0, (s, i) => s + i.totalCarbs);
    final totalFt      = ingredients.fold<double>(0, (s, i) => s + i.totalFat);
    final totalFib     = ingredients.fold<double>(0, (s, i) => s + i.totalFiber);

    return Recipe(
      id:                 id,
      name:               name,
      servings:           safeServings,
      ingredients:        ingredients,
      caloriesPerServing: totalCal  / safeServings,
      proteinPerServing:  totalProt / safeServings,
      carbsPerServing:    totalCarb / safeServings,
      fatPerServing:      totalFt   / safeServings,
      fiberPerServing:    totalFib  / safeServings,
      createdAt:          createdAt,
    );
  }

  // ── Serialisation ─────────────────────────────────────────────────────────

  factory Recipe.fromJson(Map<String, dynamic> j) {
    final rawIngredients = j['ingredients'] as List? ?? [];
    final ingredients = rawIngredients
        .cast<Map<String, dynamic>>()
        .map(RecipeIngredient.fromJson)
        .toList();

    return Recipe(
      id:                 j['id'] as String?,
      name:               j['name'] as String,
      servings:           (j['servings'] as num? ?? 1).round(),
      ingredients:        ingredients,
      caloriesPerServing: (j['calories_per_serving'] as num? ?? 0).toDouble(),
      proteinPerServing:  (j['protein_per_serving']  as num? ?? 0).toDouble(),
      carbsPerServing:    (j['carbs_per_serving']    as num? ?? 0).toDouble(),
      fatPerServing:      (j['fat_per_serving']      as num? ?? 0).toDouble(),
      fiberPerServing:    (j['fiber_per_serving']    as num? ?? 0).toDouble(),
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name':                 name,
    'servings':             servings,
    'ingredients':          ingredients.map((i) => i.toJson()).toList(),
    'calories_per_serving': caloriesPerServing,
    'protein_per_serving':  proteinPerServing,
    'carbs_per_serving':    carbsPerServing,
    'fat_per_serving':      fatPerServing,
    'fiber_per_serving':    fiberPerServing,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
  };
}
