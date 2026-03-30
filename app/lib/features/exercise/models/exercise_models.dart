import 'package:flutter/foundation.dart';

// ── Exercise definition ───────────────────────────────────────────────────────

@immutable
class Exercise {
  final String name;
  final double met; // MET value for calorie calculation
  final String category;
  final String emoji;
  final String description;

  const Exercise({
    required this.name,
    required this.met,
    required this.category,
    required this.emoji,
    required this.description,
  });

  /// calories = MET * weight_kg * duration_hours
  int calculateCalories({
    required double weightKg,
    required int durationMin,
  }) {
    final hours = durationMin / 60.0;
    return (met * weightKg * hours).round();
  }
}

// ── Exercise log entry ────────────────────────────────────────────────────────

@immutable
class ExerciseLog {
  final String? id;
  final String exerciseName;
  final String exerciseEmoji;
  final int durationMin;
  final int caloriesBurned;
  final DateTime loggedAt;

  const ExerciseLog({
    this.id,
    required this.exerciseName,
    required this.exerciseEmoji,
    required this.durationMin,
    required this.caloriesBurned,
    required this.loggedAt,
  });

  factory ExerciseLog.fromJson(Map<String, dynamic> j) => ExerciseLog(
        id:             j['id'] as String?,
        exerciseName:   j['exercise_name'] as String,
        exerciseEmoji:  j['exercise_emoji'] as String? ?? '🏃',
        durationMin:    (j['duration_min'] as num).toInt(),
        caloriesBurned: (j['calories_burned'] as num).toInt(),
        loggedAt:       DateTime.parse(j['logged_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'exercise_name':   exerciseName,
        'exercise_emoji':  exerciseEmoji,
        'duration_min':    durationMin,
        'calories_burned': caloriesBurned,
        'logged_at':       loggedAt.toUtc().toIso8601String(),
      };
}

// ── Exercise categories ───────────────────────────────────────────────────────

class ExerciseCategories {
  static const String yoga      = 'Yoga & Mindfulness';
  static const String cardio    = 'Cardio';
  static const String strength  = 'Strength & HIIT';
  static const String sports    = 'Sports';
  static const String daily     = 'Active Daily';

  static const List<String> all = [yoga, cardio, strength, sports, daily];
}
