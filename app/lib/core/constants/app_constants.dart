/// App-wide constants for Thali.
class AppConstants {
  AppConstants._();

  static const String appName = 'Thali';
  static const String appTagline = 'Your complete Indian nutrition guide';

  // ── Meal Types ────────────────────────────────────────────────────────────
  static const List<MealType> mealTypes = [
    MealType(id: 'early_morning', label: 'Early Morning', emoji: '🌅', defaultTime: '06:30'),
    MealType(id: 'breakfast',     label: 'Breakfast',     emoji: '🍳', defaultTime: '08:00'),
    MealType(id: 'mid_morning',   label: 'Mid-Morning',   emoji: '🍎', defaultTime: '10:30'),
    MealType(id: 'lunch',         label: 'Lunch',         emoji: '🍱', defaultTime: '13:00'),
    MealType(id: 'high_tea',      label: 'High Tea',      emoji: '☕', defaultTime: '16:30'),
    MealType(id: 'dinner',        label: 'Dinner',        emoji: '🌙', defaultTime: '20:00'),
    MealType(id: 'post_dinner',   label: 'Post-Dinner',   emoji: '🥛', defaultTime: '22:00'),
  ];

  // ── Activity Levels ───────────────────────────────────────────────────────
  static const List<ActivityLevel> activityLevels = [
    ActivityLevel(
      id: 'sedentary',
      label: 'Sedentary',
      description: 'Desk job, little or no exercise',
      icon: '🪑',
    ),
    ActivityLevel(
      id: 'lightly_active',
      label: 'Lightly Active',
      description: 'Light exercise 1–3 days/week',
      icon: '🚶',
    ),
    ActivityLevel(
      id: 'moderately_active',
      label: 'Moderately Active',
      description: 'Moderate exercise 3–5 days/week',
      icon: '🏃',
    ),
    ActivityLevel(
      id: 'very_active',
      label: 'Very Active',
      description: 'Hard exercise 6–7 days/week',
      icon: '🏋️',
    ),
    ActivityLevel(
      id: 'extremely_active',
      label: 'Extremely Active',
      description: 'Physical labour or athlete training',
      icon: '⚡',
    ),
  ];

  // ── Diet Preferences ──────────────────────────────────────────────────────
  static const List<DietPreference> dietPreferences = [
    DietPreference(id: 'vegetarian',     label: 'Vegetarian',    emoji: '🥦', isVeg: true),
    DietPreference(id: 'eggetarian',     label: 'Eggetarian',    emoji: '🥚', isVeg: true),
    DietPreference(id: 'non_vegetarian', label: 'Non-Vegetarian',emoji: '🍗', isVeg: false),
    DietPreference(id: 'vegan',          label: 'Vegan',         emoji: '🌱', isVeg: true),
    DietPreference(id: 'jain',           label: 'Jain',          emoji: '🕊️', isVeg: true),
  ];

  // ── Regions ───────────────────────────────────────────────────────────────
  static const List<Region> regions = [
    Region(id: 'north', label: 'North India', description: 'Roti, dal, sabzi', flag: '🏔️'),
    Region(id: 'south', label: 'South India', description: 'Rice, idli, dosa', flag: '🌴'),
    Region(id: 'east',  label: 'East India',  description: 'Rice, fish, mustard', flag: '🌊'),
    Region(id: 'west',  label: 'West India',  description: 'Poha, thepla, bhakri', flag: '🌅'),
    Region(id: 'other', label: 'Other',       description: 'Mixed or no preference', flag: '🇮🇳'),
  ];

  // ── Goals ────────────────────────────────────────────────────────────────
  static const List<Goal> goals = [
    Goal(id: 'lose_weight',   label: 'Lose Weight',   description: 'Calorie deficit + high protein', emoji: '⚖️'),
    Goal(id: 'gain_muscle',   label: 'Build Muscle',  description: 'Calorie surplus + extra protein', emoji: '💪'),
    Goal(id: 'maintain',      label: 'Stay Healthy',  description: 'Balanced diet, maintain weight', emoji: '✨'),
  ];

  // ── Medical Conditions ────────────────────────────────────────────────────
  static const List<String> medicalConditions = [
    'Type 2 Diabetes',
    'Pre-diabetes',
    'Thyroid (Hypothyroid)',
    'Thyroid (Hyperthyroid)',
    'PCOS / PCOD',
    'High Cholesterol',
    'High Blood Pressure',
    'Heart Disease',
    'Kidney Disease',
    'None',
  ];

  // ── Common Allergies ──────────────────────────────────────────────────────
  static const List<String> commonAllergies = [
    'Peanuts',
    'Dairy / Lactose',
    'Gluten (Wheat)',
    'Soy',
    'Tree Nuts',
    'Shellfish',
    'Eggs',
    'None',
  ];

  // ── Water quick-add sizes ─────────────────────────────────────────────────
  static const List<WaterOption> waterOptions = [
    WaterOption(ml: 100,  label: 'Small Sip',  emoji: '💧'),
    WaterOption(ml: 250,  label: '1 Glass',    emoji: '🥛'),
    WaterOption(ml: 500,  label: '1 Bottle',   emoji: '🍶'),
    WaterOption(ml: 1000, label: 'Large',      emoji: '🫙'),
  ];

  // ── Indian Fasting Types ──────────────────────────────────────────────────
  static const List<FastingType> fastingTypes = [
    FastingType(id: 'ekadashi',  label: 'Ekadashi',   description: 'Fruits, milk, sabudana'),
    FastingType(id: 'navratri',  label: 'Navratri',   description: 'No grains, no onion/garlic'),
    FastingType(id: 'monday',    label: 'Monday Fast', description: 'Fruits and one meal only'),
    FastingType(id: 'thursday',  label: 'Thursday Fast', description: 'One simple meal'),
    FastingType(id: 'ramadan',   label: 'Ramadan',    description: 'Sehri and Iftar only'),
    FastingType(id: 'custom',    label: 'Custom',     description: 'Custom fasting rules'),
  ];

  // ── Step Goals ───────────────────────────────────────────────────────────
  static const int defaultDailyStepGoal = 10000;
  static const int weightLossStepGoal   = 12000;

  // ── Streak Config ─────────────────────────────────────────────────────────
  static const int graceDaysPerWeek = 1; // allow 1 missed day per week

  // ── Premium Limits ────────────────────────────────────────────────────────
  static const int freeAiScansPerDay = 5;
  static const int freeHistoryDays   = 30;
}

// ── Value Objects ─────────────────────────────────────────────────────────────

class MealType {
  final String id, label, emoji, defaultTime;
  const MealType({required this.id, required this.label, required this.emoji, required this.defaultTime});
}

class ActivityLevel {
  final String id, label, description, icon;
  const ActivityLevel({required this.id, required this.label, required this.description, required this.icon});
}

class DietPreference {
  final String id, label, emoji;
  final bool isVeg;
  const DietPreference({required this.id, required this.label, required this.emoji, required this.isVeg});
}

class Region {
  final String id, label, description, flag;
  const Region({required this.id, required this.label, required this.description, required this.flag});
}

class Goal {
  final String id, label, description, emoji;
  const Goal({required this.id, required this.label, required this.description, required this.emoji});
}

class WaterOption {
  final int ml;
  final String label, emoji;
  const WaterOption({required this.ml, required this.label, required this.emoji});
}

class FastingType {
  final String id, label, description;
  const FastingType({required this.id, required this.label, required this.description});
}
