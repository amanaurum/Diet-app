import '../../core/utils/calculations.dart';

/// Core user profile model, mirrors the Supabase `users` table.
class UserProfile {
  final String id;
  final String? phone;
  final String? email;
  final String fullName;
  final int age;
  final String gender;          // 'male' | 'female' | 'other'
  final double heightCm;
  final double currentWeightKg;
  final double? targetWeightKg;
  final String activityLevel;   // 'sedentary' | 'lightly_active' | ...
  final String dietPreference;  // 'vegetarian' | 'non_vegetarian' | ...
  final String region;          // 'north' | 'south' | 'east' | 'west'
  final String goal;            // 'lose_weight' | 'gain_muscle' | 'maintain'
  final List<String> medicalConditions;
  final List<String> allergies;
  final String wakeTime;        // HH:mm
  final String sleepTime;       // HH:mm
  final String preferredLanguage;
  final String? profilePhotoUrl;
  final DateTime createdAt;

  // Calculated fields (stored for performance)
  final double? bmr;
  final double? tdee;
  final NutritionTargets? targets;

  const UserProfile({
    required this.id,
    this.phone,
    this.email,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.currentWeightKg,
    this.targetWeightKg,
    required this.activityLevel,
    required this.dietPreference,
    required this.region,
    required this.goal,
    this.medicalConditions = const [],
    this.allergies = const [],
    this.wakeTime = '06:30',
    this.sleepTime = '22:30',
    this.preferredLanguage = 'en',
    this.profilePhotoUrl,
    required this.createdAt,
    this.bmr,
    this.tdee,
    this.targets,
  });

  // ── Computed Properties ───────────────────────────────────────────────────

  String get firstName => fullName.split(' ').first;

  double get bmi => NutritionCalculations.calculateBMI(currentWeightKg, heightCm);
  String get bmiCategory => NutritionCalculations.bmiCategory(bmi);

  bool get isVegetarian =>
    dietPreference == 'vegetarian' || dietPreference == 'vegan' ||
    dietPreference == 'eggetarian' || dietPreference == 'jain';

  double get kgToGoal => (currentWeightKg - (targetWeightKg ?? currentWeightKg)).abs();

  int get estimatedWeeksToGoal => NutritionCalculations.estimatedWeeksToGoal(
    currentWeight: currentWeightKg,
    targetWeight: targetWeightKg ?? currentWeightKg,
    goal: goal,
  );

  // ── Recalculate Targets ───────────────────────────────────────────────────

  UserProfile withRecalculatedTargets() {
    final calculatedBmr = NutritionCalculations.calculateBMR(
      weightKg: currentWeightKg,
      heightCm: heightCm,
      age: age,
      gender: gender,
    );
    final calculatedTdee = NutritionCalculations.calculateTDEE(
      bmr: calculatedBmr,
      activityLevel: activityLevel,
    );
    final calculatedTargets = NutritionCalculations.calculateTargets(
      tdee: calculatedTdee,
      goal: goal,
      weightKg: currentWeightKg,
      gender: gender,
    );
    return copyWith(
      bmr: calculatedBmr,
      tdee: calculatedTdee,
      targets: calculatedTargets,
    );
  }

  // ── Serialization ─────────────────────────────────────────────────────────

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id:               json['id'] as String,
    phone:            json['phone'] as String?,
    email:            json['email'] as String?,
    fullName:         json['full_name'] as String,
    age:              json['age'] as int,
    gender:           json['gender'] as String,
    heightCm:         (json['height_cm'] as num).toDouble(),
    currentWeightKg:  (json['current_weight_kg'] as num).toDouble(),
    targetWeightKg:   json['target_weight_kg'] != null
        ? (json['target_weight_kg'] as num).toDouble() : null,
    activityLevel:    json['activity_level'] as String,
    dietPreference:   json['diet_preference'] as String,
    region:           json['region'] as String? ?? 'other',
    goal:             json['goal'] as String,
    medicalConditions: List<String>.from(json['medical_conditions'] ?? []),
    allergies:        List<String>.from(json['allergies'] ?? []),
    wakeTime:         json['wake_time'] as String? ?? '06:30',
    sleepTime:        json['sleep_time'] as String? ?? '22:30',
    preferredLanguage: json['preferred_language'] as String? ?? 'en',
    profilePhotoUrl:  json['profile_photo_url'] as String?,
    createdAt:        DateTime.parse(json['created_at'] as String),
    bmr:              json['bmr'] != null ? (json['bmr'] as num).toDouble() : null,
    tdee:             json['tdee'] != null ? (json['tdee'] as num).toDouble() : null,
  );

  Map<String, dynamic> toJson() => {
    'id':                id,
    'phone':             phone,
    'email':             email,
    'full_name':         fullName,
    'age':               age,
    'gender':            gender,
    'height_cm':         heightCm,
    'current_weight_kg': currentWeightKg,
    'target_weight_kg':  targetWeightKg,
    'activity_level':    activityLevel,
    'diet_preference':   dietPreference,
    'region':            region,
    'goal':              goal,
    'medical_conditions': medicalConditions,
    'allergies':         allergies,
    'wake_time':         wakeTime,
    'sleep_time':        sleepTime,
    'preferred_language': preferredLanguage,
    'profile_photo_url': profilePhotoUrl,
    'bmr':               bmr,
    'tdee':              tdee,
  };

  UserProfile copyWith({
    String? id, String? phone, String? email, String? fullName,
    int? age, String? gender, double? heightCm, double? currentWeightKg,
    double? targetWeightKg, String? activityLevel, String? dietPreference,
    String? region, String? goal, List<String>? medicalConditions,
    List<String>? allergies, String? wakeTime, String? sleepTime,
    String? preferredLanguage, String? profilePhotoUrl,
    double? bmr, double? tdee, NutritionTargets? targets,
  }) => UserProfile(
    id:               id              ?? this.id,
    phone:            phone           ?? this.phone,
    email:            email           ?? this.email,
    fullName:         fullName        ?? this.fullName,
    age:              age             ?? this.age,
    gender:           gender          ?? this.gender,
    heightCm:         heightCm        ?? this.heightCm,
    currentWeightKg:  currentWeightKg ?? this.currentWeightKg,
    targetWeightKg:   targetWeightKg  ?? this.targetWeightKg,
    activityLevel:    activityLevel   ?? this.activityLevel,
    dietPreference:   dietPreference  ?? this.dietPreference,
    region:           region          ?? this.region,
    goal:             goal            ?? this.goal,
    medicalConditions: medicalConditions ?? this.medicalConditions,
    allergies:        allergies       ?? this.allergies,
    wakeTime:         wakeTime        ?? this.wakeTime,
    sleepTime:        sleepTime       ?? this.sleepTime,
    preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    profilePhotoUrl:  profilePhotoUrl ?? this.profilePhotoUrl,
    createdAt:        this.createdAt,
    bmr:              bmr             ?? this.bmr,
    tdee:             tdee            ?? this.tdee,
    targets:          targets         ?? this.targets,
  );
}
