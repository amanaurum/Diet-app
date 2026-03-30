import 'dart:math' as math;

/// Relationship of a family member to the account owner.
enum MemberRelation {
  self,
  spouse,
  parent,
  child,
  sibling,
  other;

  String get label => switch (this) {
    MemberRelation.self    => 'Self',
    MemberRelation.spouse  => 'Spouse',
    MemberRelation.parent  => 'Parent',
    MemberRelation.child   => 'Child',
    MemberRelation.sibling => 'Sibling',
    MemberRelation.other   => 'Other',
  };

  String get emoji => switch (this) {
    MemberRelation.self    => '🧑',
    MemberRelation.spouse  => '💑',
    MemberRelation.parent  => '👴',
    MemberRelation.child   => '👶',
    MemberRelation.sibling => '👦',
    MemberRelation.other   => '👤',
  };

  String get dbValue => name;

  static MemberRelation fromDb(String value) =>
      MemberRelation.values.firstWhere(
        (e) => e.name == value,
        orElse: () => MemberRelation.other,
      );
}

/// Broad age category used for TDEE estimation when exact age is unknown.
enum AgeGroup {
  child,
  teen,
  adult,
  senior;

  String get label => switch (this) {
    AgeGroup.child  => 'Child (0–12)',
    AgeGroup.teen   => 'Teen (13–17)',
    AgeGroup.adult  => 'Adult (18–59)',
    AgeGroup.senior => 'Senior (60+)',
  };

  String get shortLabel => switch (this) {
    AgeGroup.child  => 'Child',
    AgeGroup.teen   => 'Teen',
    AgeGroup.adult  => 'Adult',
    AgeGroup.senior => 'Senior',
  };

  /// Representative age used in TDEE calculations when exact age is not set.
  int get representativeAge => switch (this) {
    AgeGroup.child  => 10,
    AgeGroup.teen   => 15,
    AgeGroup.adult  => 30,
    AgeGroup.senior => 65,
  };

  String get dbValue => name;

  static AgeGroup fromDb(String value) =>
      AgeGroup.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AgeGroup.adult,
      );
}

/// A member of the family tracked within the Thali app.
/// Mirrors the Supabase `family_members` table schema.
class FamilyMember {
  final String? id;

  /// The auth user who owns (created) this family profile.
  final String ownerId;

  final String firstName;

  /// Avatar emoji chosen by the user (e.g. '👦', '👩', '🧓').
  final String emoji;

  final MemberRelation relation;
  final AgeGroup ageGroup;

  /// Exact age in years — optional, improves TDEE accuracy.
  final int? ageYears;

  final double? weightKg;
  final double? heightCm;

  /// Goal identifier: 'lose_weight' | 'maintain' | 'gain_muscle' | 'grow_tall'
  final String? goal;

  /// Diet preference: 'veg' | 'non_veg' | 'vegan' | 'eggetarian'
  final String? dietPreference;

  /// Daily calorie target — auto-calculated from TDEE or set manually.
  final int? calorieTarget;

  /// Daily protein target in grams.
  final int? proteinTarget;

  /// Whether this member is the currently active tracking profile.
  final bool isActive;

  final DateTime? createdAt;

  const FamilyMember({
    this.id,
    required this.ownerId,
    required this.firstName,
    required this.emoji,
    required this.relation,
    required this.ageGroup,
    this.ageYears,
    this.weightKg,
    this.heightCm,
    this.goal,
    this.dietPreference,
    this.calorieTarget,
    this.proteinTarget,
    this.isActive = false,
    this.createdAt,
  });

  // ── Computed properties ───────────────────────────────────────────────────

  String get displayName => firstName;

  String get avatarEmoji => emoji.isNotEmpty ? emoji : firstName.substring(0, 1).toUpperCase();

  /// Estimates daily calorie need using Mifflin-St Jeor TDEE with a
  /// sedentary multiplier (1.2). Falls back to age-group averages when
  /// weight / height are not provided.
  int get estimatedCalories {
    if (calorieTarget != null) return calorieTarget!;

    final age = ageYears ?? ageGroup.representativeAge;
    final weight = weightKg ?? _defaultWeight;
    final height = heightCm ?? _defaultHeight;

    // Mifflin-St Jeor BMR (gender-neutral midpoint constant −78)
    final bmr = (10 * weight) + (6.25 * height) - (5 * age) - 78;
    final tdee = bmr * 1.2; // sedentary base multiplier

    final adjusted = switch (goal) {
      'lose_weight'  => tdee - 400,
      'gain_muscle'  => tdee + 300,
      'grow_tall'    => tdee + 200,
      _              => tdee,         // maintain / null
    };

    // Safety floors per age group
    final floor = switch (ageGroup) {
      AgeGroup.child  => 1000.0,
      AgeGroup.teen   => 1400.0,
      AgeGroup.adult  => 1200.0,
      AgeGroup.senior => 1100.0,
    };

    return math.max(adjusted, floor).round();
  }

  /// Estimated protein target in grams per day.
  int get estimatedProtein {
    if (proteinTarget != null) return proteinTarget!;
    final weight = weightKg ?? _defaultWeight;
    final multiplier = switch (goal) {
      'gain_muscle' => 1.6,
      'lose_weight' => 1.4,
      _             => 1.1,
    };
    return (weight * multiplier).round();
  }

  double get _defaultWeight => switch (ageGroup) {
    AgeGroup.child  => 30.0,
    AgeGroup.teen   => 55.0,
    AgeGroup.adult  => 65.0,
    AgeGroup.senior => 60.0,
  };

  double get _defaultHeight => switch (ageGroup) {
    AgeGroup.child  => 130.0,
    AgeGroup.teen   => 160.0,
    AgeGroup.adult  => 165.0,
    AgeGroup.senior => 162.0,
  };

  String get goalLabel => switch (goal) {
    'lose_weight'  => 'Lose Weight',
    'maintain'     => 'Stay Healthy',
    'gain_muscle'  => 'Build Muscle',
    'grow_tall'    => 'Grow Tall',
    _              => 'Stay Healthy',
  };

  String get dietLabel => switch (dietPreference) {
    'veg'        => 'Vegetarian',
    'non_veg'    => 'Non-Veg',
    'vegan'      => 'Vegan',
    'eggetarian' => 'Eggetarian',
    _            => 'Vegetarian',
  };

  bool get isVegetarian =>
      dietPreference == 'veg' ||
      dietPreference == 'vegan' ||
      dietPreference == 'eggetarian';

  // ── Serialization ─────────────────────────────────────────────────────────

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
    id:             j['id'] as String?,
    ownerId:        j['owner_id'] as String,
    firstName:      j['first_name'] as String,
    emoji:          j['emoji'] as String? ?? '👤',
    relation:       MemberRelation.fromDb(j['relation'] as String? ?? 'other'),
    ageGroup:       AgeGroup.fromDb(j['age_group'] as String? ?? 'adult'),
    ageYears:       j['age_years'] as int?,
    weightKg:       j['weight_kg'] != null ? (j['weight_kg'] as num).toDouble() : null,
    heightCm:       j['height_cm'] != null ? (j['height_cm'] as num).toDouble() : null,
    goal:           j['goal'] as String?,
    dietPreference: j['diet_preference'] as String?,
    calorieTarget:  j['calorie_target'] as int?,
    proteinTarget:  j['protein_target'] as int?,
    isActive:       j['is_active'] as bool? ?? false,
    createdAt:      j['created_at'] != null
        ? DateTime.parse(j['created_at'] as String)
        : null,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'owner_id':       ownerId,
    'first_name':     firstName,
    'emoji':          emoji,
    'relation':       relation.dbValue,
    'age_group':      ageGroup.dbValue,
    'age_years':      ageYears,
    'weight_kg':      weightKg,
    'height_cm':      heightCm,
    'goal':           goal,
    'diet_preference': dietPreference,
    'calorie_target': calorieTarget,
    'protein_target': proteinTarget,
    'is_active':      isActive,
  };

  FamilyMember copyWith({
    String? id,
    String? ownerId,
    String? firstName,
    String? emoji,
    MemberRelation? relation,
    AgeGroup? ageGroup,
    int? ageYears,
    double? weightKg,
    double? heightCm,
    String? goal,
    String? dietPreference,
    int? calorieTarget,
    int? proteinTarget,
    bool? isActive,
    DateTime? createdAt,
  }) => FamilyMember(
    id:             id             ?? this.id,
    ownerId:        ownerId        ?? this.ownerId,
    firstName:      firstName      ?? this.firstName,
    emoji:          emoji          ?? this.emoji,
    relation:       relation       ?? this.relation,
    ageGroup:       ageGroup       ?? this.ageGroup,
    ageYears:       ageYears       ?? this.ageYears,
    weightKg:       weightKg       ?? this.weightKg,
    heightCm:       heightCm       ?? this.heightCm,
    goal:           goal           ?? this.goal,
    dietPreference: dietPreference ?? this.dietPreference,
    calorieTarget:  calorieTarget  ?? this.calorieTarget,
    proteinTarget:  proteinTarget  ?? this.proteinTarget,
    isActive:       isActive       ?? this.isActive,
    createdAt:      createdAt      ?? this.createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is FamilyMember && other.id == id && other.ownerId == ownerId;

  @override
  int get hashCode => Object.hash(id, ownerId);
}
