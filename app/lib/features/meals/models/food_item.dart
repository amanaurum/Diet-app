/// Represents a food item in the nutrition database.
/// Mirrors the `food_items` Supabase table.
class FoodItem {
  final String id;
  final String name;
  final String? nameHindi;
  final Map<String, String>? nameRegional; // {'tamil': '...', 'telugu': '...'}
  final String category;    // 'grain','dal','sabzi','meat','dairy','snack','sweet','beverage','fruit'
  final String? subcategory;
  final String region;      // 'north','south','east','west','pan_india'
  final bool isVegetarian;
  final bool isVegan;
  final bool isJainFriendly;
  final bool isFastingFood;

  // Per 100g nutrition
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double? sugarPer100g;
  final double? sodiumMgPer100g;
  final double? ironMgPer100g;
  final double? calciumMgPer100g;

  // Standard serving
  final double standardServingSizeG;
  final String standardServingUnit;    // 'katori','piece','cup','plate','glass'
  final String standardServingDesc;   // '1 medium roti (35g flour)'

  // Cooking style variants (per standard serving)
  final double? caloriesHomeCooked;
  final double? caloriesRestaurant;

  final int? glycemicIndex;
  final String dataSource;        // 'IFCT_2017','INDB_2024','nutritionix','user'
  final String confidenceLevel;   // 'lab_verified','calculated','user_submitted'
  final String? referenceImageUrl;
  /// AI-scan aliases: alternate names Claude Vision may return for this food.
  /// Used by [LocalFoodsDb.findByAiName] to map vision output → DB entry.
  /// E.g. Butter Chicken has tags: ['murgh makhani', 'chicken makhani']
  final List<String> searchTags;

  const FoodItem({
    required this.id,
    required this.name,
    this.nameHindi,
    this.nameRegional,
    required this.category,
    this.subcategory,
    this.region = 'pan_india',
    this.isVegetarian = true,
    this.isVegan = false,
    this.isJainFriendly = false,
    this.isFastingFood = false,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.fiberPer100g = 0,
    this.sugarPer100g,
    this.sodiumMgPer100g,
    this.ironMgPer100g,
    this.calciumMgPer100g,
    required this.standardServingSizeG,
    required this.standardServingUnit,
    required this.standardServingDesc,
    this.caloriesHomeCooked,
    this.caloriesRestaurant,
    this.glycemicIndex,
    this.dataSource = 'IFCT_2017',
    this.confidenceLevel = 'lab_verified',
    this.referenceImageUrl,
    this.searchTags = const [],
  });

  // ── Computed per-serving nutrition ────────────────────────────────────────

  double caloriesPerServing([String style = 'home_cooked']) {
    if (style == 'restaurant' && caloriesRestaurant != null) {
      return caloriesRestaurant!;
    }
    if (style == 'home_cooked' && caloriesHomeCooked != null) {
      return caloriesHomeCooked!;
    }
    return caloriesPer100g * standardServingSizeG / 100;
  }

  double get proteinPerServing  => proteinPer100g  * standardServingSizeG / 100;
  double get carbsPerServing    => carbsPer100g    * standardServingSizeG / 100;
  double get fatPerServing      => fatPer100g      * standardServingSizeG / 100;
  double get fiberPerServing    => fiberPer100g    * standardServingSizeG / 100;

  /// Compute nutrition for an arbitrary quantity (in servings).
  NutritionForPortion nutritionFor(double quantity, [String style = 'home_cooked']) {
    final multiplier = quantity;
    return NutritionForPortion(
      calories: caloriesPerServing(style) * multiplier,
      proteinG: proteinPerServing  * multiplier,
      carbsG:   carbsPerServing    * multiplier,
      fatG:     fatPerServing      * multiplier,
      fiberG:   fiberPerServing    * multiplier,
    );
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
    id:                  json['id'] as String,
    name:                json['name'] as String,
    nameHindi:           json['name_hindi'] as String?,
    category:            json['category'] as String,
    subcategory:         json['subcategory'] as String?,
    region:              json['region'] as String? ?? 'pan_india',
    isVegetarian:        json['is_vegetarian'] as bool? ?? true,
    isVegan:             json['is_vegan'] as bool? ?? false,
    isJainFriendly:      json['is_jain_friendly'] as bool? ?? false,
    isFastingFood:       json['is_fasting_food'] as bool? ?? false,
    caloriesPer100g:     (json['calories_per_100g'] as num).toDouble(),
    proteinPer100g:      (json['protein_per_100g'] as num).toDouble(),
    carbsPer100g:        (json['carbs_per_100g'] as num).toDouble(),
    fatPer100g:          (json['fat_per_100g'] as num).toDouble(),
    fiberPer100g:        (json['fiber_per_100g'] as num? ?? 0).toDouble(),
    standardServingSizeG: (json['standard_serving_size_g'] as num).toDouble(),
    standardServingUnit:  json['standard_serving_unit'] as String,
    standardServingDesc:  json['standard_serving_description'] as String,
    caloriesHomeCooked:   json['calories_home_cooked'] != null
        ? (json['calories_home_cooked'] as num).toDouble() : null,
    caloriesRestaurant:   json['calories_restaurant'] != null
        ? (json['calories_restaurant'] as num).toDouble() : null,
    glycemicIndex:        json['glycemic_index'] as int?,
    dataSource:           json['data_source'] as String? ?? 'IFCT_2017',
    confidenceLevel:      json['confidence_level'] as String? ?? 'lab_verified',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'name_hindi': nameHindi,
    'category': category, 'region': region,
    'is_vegetarian': isVegetarian, 'is_vegan': isVegan,
    'calories_per_100g': caloriesPer100g, 'protein_per_100g': proteinPer100g,
    'carbs_per_100g': carbsPer100g, 'fat_per_100g': fatPer100g,
    'fiber_per_100g': fiberPer100g,
    'standard_serving_size_g': standardServingSizeG,
    'standard_serving_unit': standardServingUnit,
    'standard_serving_description': standardServingDesc,
  };
}

class NutritionForPortion {
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  const NutritionForPortion({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
  });
}
