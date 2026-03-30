import 'package:flutter/foundation.dart';

enum FastingType {
  intermittent16_8,
  intermittent18_6,
  omad,
  navratri,
  ekadashi,
  ramadan,
  custom;

  String get label => switch (this) {
        intermittent16_8 => '16:8 Intermittent',
        intermittent18_6 => '18:6 Intermittent',
        omad             => 'One Meal a Day',
        navratri         => 'Navratri Fast',
        ekadashi         => 'Ekadashi Fast',
        ramadan          => 'Ramadan Fast',
        custom           => 'Custom Fast',
      };

  String get emoji => switch (this) {
        intermittent16_8 => '⏱️',
        intermittent18_6 => '⏰',
        omad             => '🍽️',
        navratri         => '🪔',
        ekadashi         => '🌕',
        ramadan          => '🌙',
        custom           => '⚙️',
      };

  String get description => switch (this) {
        intermittent16_8 => 'Fast 16h, eat in 8h window',
        intermittent18_6 => 'Fast 18h, eat in 6h window',
        omad             => 'One meal per day (23h fast)',
        navratri         => 'No grains, no onion or garlic',
        ekadashi         => 'Fruits, milk, sabudana allowed',
        ramadan          => 'Sehri to Iftar, approx 14–18h',
        custom           => 'Set your own fasting duration',
      };

  /// Target duration in hours (null for navratri/ekadashi which are day-based)
  double? get targetHours => switch (this) {
        intermittent16_8 => 16,
        intermittent18_6 => 18,
        omad             => 23,
        navratri         => null,
        ekadashi         => null,
        ramadan          => 16,
        custom           => null,
      };

  List<String> get allowedFoods => switch (this) {
        navratri => [
          'Sendha namak (rock salt) only',
          'Kuttu (buckwheat) flour — roti or puri',
          'Sabudana (tapioca pearls)',
          'Rajgira (amaranth) flour',
          'Singhara (water chestnut) flour',
          'Potatoes and sweet potatoes',
          'All fresh fruits',
          'Milk, curd, paneer, ghee',
          'Makhana (fox nuts)',
          'Dry fruits and nuts',
          'Rock candy (mishri) and sugar',
          'Coconut',
        ],
        ekadashi => [
          'All fresh fruits',
          'Milk, curd, and buttermilk',
          'Sabudana (tapioca pearls)',
          'Makhana (fox nuts)',
          'Dry fruits and nuts',
          'Coconut and coconut water',
          'Sendha namak (rock salt)',
          'Potatoes and sweet potatoes',
          'Ginger and cumin (jeera)',
        ],
        ramadan => [
          'Sehri: eat a balanced pre-dawn meal',
          'Dates — traditional Iftar opener',
          'Water and fresh juices for Iftar',
          'Fruits — watermelon, bananas, dates',
          'Khajoor (dates) for quick energy',
          'Soup and light starters first',
          'Avoid fried foods and heavy biryanis',
          'Drink plenty of water between Iftar and Sehri',
        ],
        intermittent16_8 || intermittent18_6 || omad => [
          'Black coffee or black tea (zero calorie)',
          'Plain water — stay hydrated',
          'Sparkling water or soda water',
          'Green tea or herbal teas',
          'Apple cider vinegar in water',
          'Electrolyte drinks (no sugar)',
          'Break fast gently — fruits or light meal',
          'Avoid high-carb foods immediately at break',
        ],
        custom => [
          'Follow your own fasting rules',
          'Stay hydrated with water',
          'Herbal teas are generally safe',
          'Break fast gently',
        ],
      };

  List<String> get tips => switch (this) {
        navratri => [
          'Use sendha namak only — regular salt is not allowed',
          'Kuttu roti with aloo sabzi is a satisfying navratri meal',
          'Sabudana khichdi or vada are traditional fasting foods',
          'Avoid onion, garlic, non-veg, and all grains',
          'Makhana (fox nuts) make a great crunchy snack',
          'Singhara halwa is a popular navratri dessert',
          'Stay hydrated with coconut water and fruit juices',
          'Rajgira ladoo gives sustained energy throughout the day',
        ],
        ekadashi => [
          'Ekadashi falls on the 11th lunar day twice a month',
          'Complete grain-free fasting is traditional',
          'Sabudana kheer is a popular ekadashi meal',
          'Makhana kheer or makhana sabzi are also great options',
          'Fruit salad with rock salt (sendha namak) is refreshing',
          'Some people observe nirjala (waterless) ekadashi — consult your doctor',
          'Break the fast on Dwadashi (next day) with wholesome food',
        ],
        ramadan => [
          'Sehri should be high in protein and complex carbs for sustained energy',
          'Oats with milk, eggs, and fruits are ideal sehri foods',
          'Begin Iftar with dates and water as per tradition',
          'Avoid deep-fried starters like samosas — eat fruits and soup first',
          'Hydrate well between Iftar and Sehri (8+ glasses)',
          'Avoid caffeinated drinks during non-fasting hours — they dehydrate',
          'Include Indian lentils and dal at Iftar for slow-digesting protein',
          'Haleem, shorba, or harira soup are excellent Iftar starters',
        ],
        intermittent16_8 || intermittent18_6 => [
          'Drink water, black coffee, or green tea during the fasting window',
          'Break your fast with a light, protein-rich meal',
          'Dal, paneer, or eggs are ideal first foods after fasting',
          'Avoid breaking fast with high-sugar foods',
          'Align your eating window with your natural circadian rhythm',
          'Sleep through part of your fasting window to make it easier',
          'Light walks during fasting are perfectly fine',
          'Hunger pangs usually peak then subside after 30 minutes',
        ],
        omad => [
          'OMAD is advanced — start with 16:8 if you are new to fasting',
          'Make your one meal nutrient-dense: dal, sabzi, roti, salad',
          'Prioritise protein, healthy fats, and fibre in your meal',
          'Water, black coffee, and teas are allowed throughout the day',
          'Consult a doctor if you have diabetes or blood pressure issues',
          'Social eating can be challenging — plan your meal window carefully',
        ],
        custom => [
          'Set a clear start and end time for your fast',
          'Stay hydrated throughout your fasting window',
          'Break your fast gently with light, easy-to-digest foods',
          'Listen to your body — end the fast if you feel unwell',
        ],
      };

  /// Convert enum to/from string for storage
  static FastingType fromString(String value) => switch (value) {
        'intermittent16_8' => FastingType.intermittent16_8,
        'intermittent18_6' => FastingType.intermittent18_6,
        'omad'             => FastingType.omad,
        'navratri'         => FastingType.navratri,
        'ekadashi'         => FastingType.ekadashi,
        'ramadan'          => FastingType.ramadan,
        _                  => FastingType.custom,
      };

  String get storageKey => switch (this) {
        intermittent16_8 => 'intermittent16_8',
        intermittent18_6 => 'intermittent18_6',
        omad             => 'omad',
        navratri         => 'navratri',
        ekadashi         => 'ekadashi',
        ramadan          => 'ramadan',
        custom           => 'custom',
      };
}

// ── FastSession ───────────────────────────────────────────────────────────────

@immutable
class FastSession {
  final String? id;
  final FastingType type;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isActive;
  /// For custom fasts: user-specified target in hours
  final double? customTargetHours;

  const FastSession({
    this.id,
    required this.type,
    required this.startTime,
    this.endTime,
    this.isActive = true,
    this.customTargetHours,
  });

  Duration get elapsed {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  /// Target duration for this session (null = open-ended)
  Duration? get targetDuration {
    final hours = customTargetHours ?? type.targetHours;
    if (hours == null) return null;
    return Duration(minutes: (hours * 60).round());
  }

  /// 0.0 – 1.0 progress (capped at 1.0 even if over)
  double get progressFraction {
    final target = targetDuration;
    if (target == null || target.inSeconds == 0) return 0.0;
    return (elapsed.inSeconds / target.inSeconds).clamp(0.0, 1.0);
  }

  bool get isCompleted {
    final target = targetDuration;
    if (target == null) return false;
    return elapsed >= target;
  }

  factory FastSession.fromJson(Map<String, dynamic> j) => FastSession(
        id:                j['id'] as String?,
        type:              FastingType.fromString(j['fast_type'] as String),
        startTime:         DateTime.parse(j['started_at'] as String),
        endTime:           j['ended_at'] != null
            ? DateTime.parse(j['ended_at'] as String)
            : null,
        isActive:          j['is_active'] as bool? ?? true,
        customTargetHours: j['custom_target_hours'] != null
            ? (j['custom_target_hours'] as num).toDouble()
            : null,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'fast_type':           type.storageKey,
        'started_at':          startTime.toUtc().toIso8601String(),
        'ended_at':            endTime?.toUtc().toIso8601String(),
        'is_active':           isActive,
        if (customTargetHours != null) 'custom_target_hours': customTargetHours,
      };

  FastSession copyWith({
    String? id,
    FastingType? type,
    DateTime? startTime,
    DateTime? endTime,
    bool? isActive,
    double? customTargetHours,
  }) =>
      FastSession(
        id:                id                ?? this.id,
        type:              type              ?? this.type,
        startTime:         startTime         ?? this.startTime,
        endTime:           endTime           ?? this.endTime,
        isActive:          isActive          ?? this.isActive,
        customTargetHours: customTargetHours ?? this.customTargetHours,
      );
}

// ── Upcoming Religious Fast ───────────────────────────────────────────────────

@immutable
class UpcomingFast {
  final String name;
  final DateTime date;
  final FastingType type;
  final String description;

  const UpcomingFast({
    required this.name,
    required this.date,
    required this.type,
    required this.description,
  });

  factory UpcomingFast.fromJson(Map<String, dynamic> j) => UpcomingFast(
        name:        j['name'] as String,
        date:        DateTime.parse(j['date'] as String),
        type:        FastingType.fromString(j['type'] as String),
        description: j['description'] as String? ?? '',
      );

  int get daysUntil => date.difference(DateTime.now()).inDays;
}
