import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../shared/models/user_profile.dart';

// ── User Profile Provider ─────────────────────────────────────────────────────

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return null;

  final supabase = ref.watch(supabaseProvider);
  final data = await supabase
      .from('users')
      .select()
      .eq('id', authUser.id)
      .maybeSingle();

  if (data == null) return null;
  return UserProfile.fromJson(data);
});

// ── Daily Log Model ───────────────────────────────────────────────────────────

class MealLogEntry {
  final String id;
  final String mealType;
  final String foodName;
  final double quantity;
  final String unit;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final DateTime loggedAt;
  final String? photoUrl;

  const MealLogEntry({
    required this.id,
    required this.mealType,
    required this.foodName,
    required this.quantity,
    required this.unit,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.loggedAt,
    this.photoUrl,
  });

  factory MealLogEntry.fromJson(Map<String, dynamic> j) => MealLogEntry(
    id:        j['id'] as String,
    mealType:  j['meal_type'] as String,
    foodName:  j['food_name'] as String,
    quantity:  (j['quantity'] as num).toDouble(),
    unit:      j['unit'] as String? ?? 'serving',
    calories:  (j['calories'] as num).round(),
    proteinG:  (j['protein_g'] as num).toDouble(),
    carbsG:    (j['carbs_g'] as num).toDouble(),
    fatG:      (j['fat_g'] as num).toDouble(),
    fiberG:    (j['fiber_g'] as num).toDouble(),
    loggedAt:  DateTime.parse(j['logged_at'] as String),
    photoUrl:  j['photo_url'] as String?,
  );
}

class DailySummary {
  final int totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final double totalFiberG;
  final int waterMl;
  final int steps;
  final List<MealLogEntry> entries;

  const DailySummary({
    this.totalCalories = 0,
    this.totalProteinG = 0,
    this.totalCarbsG = 0,
    this.totalFatG = 0,
    this.totalFiberG = 0,
    this.waterMl = 0,
    this.steps = 0,
    this.entries = const [],
  });

  List<MealLogEntry> entriesForMeal(String mealType) =>
      entries.where((e) => e.mealType == mealType).toList();
}

// ── Daily Summary Provider ────────────────────────────────────────────────────

final dailySummaryProvider = FutureProvider<DailySummary>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return const DailySummary();

  final supabase = ref.watch(supabaseProvider);
  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day).toUtc().toIso8601String();
  final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59).toUtc().toIso8601String();

  final results = await Future.wait([
    // Meal logs
    supabase
        .from('meal_logs')
        .select()
        .eq('user_id', authUser.id)
        .gte('logged_at', startOfDay)
        .lte('logged_at', endOfDay),
    // Water logs
    supabase
        .from('water_logs')
        .select('amount_ml')
        .eq('user_id', authUser.id)
        .gte('logged_at', startOfDay)
        .lte('logged_at', endOfDay),
  ]);

  final mealLogs = (results[0] as List).cast<Map<String, dynamic>>();
  final waterLogs = (results[1] as List).cast<Map<String, dynamic>>();

  final entries = mealLogs.map(MealLogEntry.fromJson).toList();
  final totalWater = waterLogs.fold<int>(0, (sum, w) => sum + (w['amount_ml'] as int));

  return DailySummary(
    totalCalories: entries.fold(0, (s, e) => s + e.calories),
    totalProteinG: entries.fold(0.0, (s, e) => s + e.proteinG),
    totalCarbsG:   entries.fold(0.0, (s, e) => s + e.carbsG),
    totalFatG:     entries.fold(0.0, (s, e) => s + e.fatG),
    totalFiberG:   entries.fold(0.0, (s, e) => s + e.fiberG),
    waterMl:       totalWater,
    entries:       entries,
  );
});
