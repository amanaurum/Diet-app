/// Nutritional calculation utilities for Thali.
/// Based on ICMR-NIN 2024 guidelines and Mifflin-St Jeor equations.
class NutritionCalculations {
  NutritionCalculations._();

  // ── BMR via Mifflin-St Jeor ───────────────────────────────────────────────

  /// Calculates Basal Metabolic Rate using the Mifflin-St Jeor equation.
  /// Most accurate validated equation for Indian body types.
  ///
  /// [weightKg] in kilograms, [heightCm] in centimetres, [age] in years.
  static double calculateBMR({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,   // 'male' | 'female' | 'other'
  }) {
    // Mifflin-St Jeor: BMR = (10 × w) + (6.25 × h) - (5 × a) ± constant
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return gender == 'male' ? base + 5 : base - 161;
  }

  // ── TDEE ──────────────────────────────────────────────────────────────────

  /// TDEE activity multipliers per ICMR-NIN PAL definitions.
  static const Map<String, double> _activityMultipliers = {
    'sedentary':          1.2,    // desk job, no exercise
    'lightly_active':     1.375,  // 1–3 days/week light exercise
    'moderately_active':  1.55,   // 3–5 days/week moderate exercise
    'very_active':        1.725,  // 6–7 days/week hard exercise
    'extremely_active':   1.9,    // athlete or physical labour job
  };

  static double calculateTDEE({
    required double bmr,
    required String activityLevel,
  }) {
    final multiplier = _activityMultipliers[activityLevel] ?? 1.2;
    return bmr * multiplier;
  }

  // ── Daily Targets ─────────────────────────────────────────────────────────

  static NutritionTargets calculateTargets({
    required double tdee,
    required String goal,   // 'lose_weight' | 'gain_muscle' | 'maintain'
    required double weightKg,
    required String gender,
  }) {
    double calorieTarget;
    double proteinTarget;

    switch (goal) {
      case 'lose_weight':
        // 500 kcal deficit → ~0.5 kg/week loss
        calorieTarget = tdee - 500;
        // Safety floor: 1200 kcal (women), 1500 kcal (men)
        final floor = gender == 'male' ? 1500.0 : 1200.0;
        calorieTarget = calorieTarget.clamp(floor, tdee);
        // Higher protein to preserve muscle: 1.4 g/kg
        proteinTarget = weightKg * 1.4;
        break;
      case 'gain_muscle':
        calorieTarget = tdee + 300;
        proteinTarget = weightKg * 1.8;
        break;
      default: // maintain
        calorieTarget = tdee;
        proteinTarget = weightKg * 1.0;
    }

    // Macro split: protein first, then fat 25%, rest carbs
    final proteinCals = proteinTarget * 4;
    final fatCals     = calorieTarget * 0.25;
    final carbCals    = calorieTarget - proteinCals - fatCals;

    return NutritionTargets(
      calories:  calorieTarget.round(),
      proteinG:  proteinTarget.round(),
      carbsG:    (carbCals / 4).round(),
      fatG:      (fatCals / 9).round(),
      fiberG:    25,   // ICMR-NIN minimum
      waterMl:   (weightKg * 35).round(), // 35 ml/kg/day
    );
  }

  // ── South Asian BMI ───────────────────────────────────────────────────────

  static double calculateBMI(double weightKg, double heightCm) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  /// WHO-revised BMI categories for South Asians.
  /// Overweight threshold: 23.0 (vs 25.0 global); Obese: 27.5 (vs 30.0 global).
  static String bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 23.0) return 'Normal';
    if (bmi < 27.5) return 'Overweight';
    return 'Obese';
  }

  // ── Steps → Calories ─────────────────────────────────────────────────────

  /// Estimated calories burned from step count.
  /// Formula: kcal = steps × 0.04 × (weight_kg / 65)
  static double stepsToCalories(int steps, double weightKg) {
    return steps * 0.04 * (weightKg / 65);
  }

  // ── Water Target ─────────────────────────────────────────────────────────

  /// Personalized water target in ml.
  /// Base: 35 ml/kg/day. Add 500 ml per 30 min of exercise.
  static int calculateWaterTarget({
    required double weightKg,
    int exerciseMinutes = 0,
  }) {
    final base = (weightKg * 35).round();
    final exerciseBonus = (exerciseMinutes / 30 * 500).round();
    return base + exerciseBonus;
  }

  // ── Weight Loss Timeline ──────────────────────────────────────────────────

  /// Estimated weeks to reach goal weight at a 500 kcal/day deficit.
  static int estimatedWeeksToGoal({
    required double currentWeight,
    required double targetWeight,
    required String goal,
  }) {
    if (goal != 'lose_weight') return 0;
    final kgToLose = (currentWeight - targetWeight).abs();
    if (kgToLose <= 0) return 0;
    // 500 kcal deficit = ~0.5 kg/week
    return (kgToLose / 0.5).ceil();
  }

  // ── Plateau Detection ─────────────────────────────────────────────────────

  /// Returns true if the 14-day rolling weight loss rate is less than
  /// 30% of the expected rate, indicating metabolic adaptation.
  static bool isPlateauing({
    required List<double> recentWeights, // chronological, 14+ entries
    required double expectedWeeklyLossKg,
    required double loggingCompletionRate, // 0.0 to 1.0
  }) {
    if (recentWeights.length < 14) return false;
    if (loggingCompletionRate < 0.7) return false; // poor logging ≠ plateau

    final last14 = recentWeights.sublist(recentWeights.length - 14);
    final actualLoss = last14.first - last14.last; // total over 14 days
    final actualWeeklyRate = actualLoss / 2; // per week

    return actualWeeklyRate < expectedWeeklyLossKg * 0.3;
  }

  // ── Empirical TDEE ────────────────────────────────────────────────────────

  /// Calculate actual TDEE from intake vs weight change data.
  /// More accurate than Mifflin-St Jeor after 14+ days of tracking.
  ///
  /// 7,700 kcal ≈ 1 kg of body fat
  static double empiricalTDEE({
    required double avgDailyCaloriesConsumed,
    required double weightChangeKgOver14Days,
  }) {
    final calorieBalance = weightChangeKgOver14Days * 7700;
    return avgDailyCaloriesConsumed + (calorieBalance / 14);
  }
}

/// Immutable data class for all daily nutrition targets.
class NutritionTargets {
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int fiberG;
  final int waterMl;

  const NutritionTargets({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.waterMl,
  });

  int get waterGlasses => (waterMl / 250).ceil();

  NutritionTargets copyWith({
    int? calories, int? proteinG, int? carbsG,
    int? fatG, int? fiberG, int? waterMl,
  }) => NutritionTargets(
    calories: calories ?? this.calories,
    proteinG: proteinG ?? this.proteinG,
    carbsG:   carbsG   ?? this.carbsG,
    fatG:     fatG     ?? this.fatG,
    fiberG:   fiberG   ?? this.fiberG,
    waterMl:  waterMl  ?? this.waterMl,
  );

  @override
  String toString() =>
    'NutritionTargets(cal: $calories, pro: ${proteinG}g, carb: ${carbsG}g, fat: ${fatG}g, fiber: ${fiberG}g, water: ${waterMl}ml)';
}
