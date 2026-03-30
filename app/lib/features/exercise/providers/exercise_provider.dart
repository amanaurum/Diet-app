import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exercise_models.dart';
import '../data/exercises_data.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

// ── Today's exercise logs ─────────────────────────────────────────────────────

final todayExerciseProvider =
    FutureProvider.autoDispose<List<ExerciseLog>>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return [];

  final supabase = ref.watch(supabaseProvider);
  final today = DateTime.now();
  final startOfDay =
      DateTime(today.year, today.month, today.day).toUtc().toIso8601String();
  final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59)
      .toUtc()
      .toIso8601String();

  try {
    final data = await supabase
        .from('exercise_logs')
        .select()
        .eq('user_id', authUser.id)
        .gte('logged_at', startOfDay)
        .lte('logged_at', endOfDay)
        .order('logged_at', ascending: false);

    return (data as List)
        .cast<Map<String, dynamic>>()
        .map(ExerciseLog.fromJson)
        .toList();
  } catch (_) {
    return [];
  }
});

// ── Total calories burned today ───────────────────────────────────────────────

final todayCaloriesBurnedProvider =
    Provider.autoDispose<int>((ref) {
  final logs = ref.watch(todayExerciseProvider).value ?? [];
  return logs.fold(0, (sum, log) => sum + log.caloriesBurned);
});

// ── Exercise actions ──────────────────────────────────────────────────────────

class ExerciseActions {
  final Ref _ref;
  ExerciseActions(this._ref);

  SupabaseClient get _supabase => _ref.read(supabaseProvider);

  Future<ExerciseLog> logExercise(
    String exerciseName,
    int durationMin,
  ) async {
    final authUser = _ref.read(authProvider).value;
    if (authUser == null) throw Exception('Not authenticated');

    // Get weight from user profile for calorie calculation
    final profile = await _ref.read(userProfileProvider.future);
    final weightKg = profile?.currentWeightKg ?? 70.0;

    // Find the exercise to get MET
    final exercise = exerciseByName(exerciseName);
    final met = exercise?.met ?? 4.0;
    final caloriesBurned =
        (met * weightKg * (durationMin / 60.0)).round();

    final emoji = exercise?.emoji ?? '🏃';

    final payload = {
      'user_id':         authUser.id,
      'exercise_name':   exerciseName,
      'exercise_emoji':  emoji,
      'duration_min':    durationMin,
      'calories_burned': caloriesBurned,
      'logged_at':       DateTime.now().toUtc().toIso8601String(),
    };

    final data = await _supabase
        .from('exercise_logs')
        .insert(payload)
        .select()
        .single();

    // Refresh today's logs
    _ref.invalidate(todayExerciseProvider);

    return ExerciseLog.fromJson(data);
  }

  Future<void> deleteLog(String logId) async {
    final authUser = _ref.read(authProvider).value;
    if (authUser == null) throw Exception('Not authenticated');

    await _supabase
        .from('exercise_logs')
        .delete()
        .eq('id', logId)
        .eq('user_id', authUser.id);

    _ref.invalidate(todayExerciseProvider);
  }
}

final exerciseActionsProvider = Provider<ExerciseActions>((ref) {
  return ExerciseActions(ref);
});
