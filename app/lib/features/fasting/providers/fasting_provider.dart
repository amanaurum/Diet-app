import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/fasting_models.dart';
import '../../auth/providers/auth_provider.dart';

// ── Active Fast Provider ──────────────────────────────────────────────────────

/// Returns the currently active fast session, or null if not fasting.
final activeFastProvider = FutureProvider.autoDispose<FastSession?>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return null;

  final supabase = ref.watch(supabaseProvider);

  try {
    final data = await supabase
        .from('fasting_logs')
        .select()
        .eq('user_id', authUser.id)
        .eq('is_active', true)
        .order('started_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) return null;
    return FastSession.fromJson(data);
  } catch (_) {
    return null;
  }
});

// ── Upcoming Religious Fasts Provider ────────────────────────────────────────

/// Returns the next 3 upcoming Indian religious fasts.
/// Falls back to a hard-coded calendar if backend is unavailable.
final upcomingFastsProvider =
    FutureProvider.autoDispose<List<UpcomingFast>>((ref) async {
  final supabase = ref.watch(supabaseProvider);

  try {
    final now = DateTime.now();
    final data = await supabase
        .from('upcoming_fasts')
        .select()
        .gte('date', now.toIso8601String())
        .order('date', ascending: true)
        .limit(3);

    return (data as List)
        .cast<Map<String, dynamic>>()
        .map(UpcomingFast.fromJson)
        .toList();
  } catch (_) {
    // Hard-coded upcoming fasts as fallback
    return _generateUpcomingFasts();
  }
});

/// Generates upcoming religious fasts for the current / next calendar year.
List<UpcomingFast> _generateUpcomingFasts() {
  final now = DateTime.now();
  final year = now.year;

  final candidates = <UpcomingFast>[
    UpcomingFast(
      name: 'Navratri (Chaitra)',
      date: DateTime(year, 4, 9),
      type: FastingType.navratri,
      description: 'Nine nights dedicated to Goddess Durga — no grains, no onion or garlic',
    ),
    UpcomingFast(
      name: 'Navratri (Shardiya)',
      date: DateTime(year, 10, 3),
      type: FastingType.navratri,
      description: 'Autumn Navratri — kuttu, sabudana, fruits, and sendha namak allowed',
    ),
    UpcomingFast(
      name: 'Ekadashi',
      date: _nextEkadashi(now),
      type: FastingType.ekadashi,
      description: '11th lunar day — grains avoided, fruits and milk allowed',
    ),
    UpcomingFast(
      name: 'Maha Shivratri',
      date: DateTime(year, 2, 26),
      type: FastingType.custom,
      description: 'Night fast for Lord Shiva — fruits and milk traditionally consumed',
    ),
    UpcomingFast(
      name: 'Janmashtami',
      date: DateTime(year, 8, 16),
      type: FastingType.custom,
      description: 'Fast until midnight for Lord Krishna — fruits and water consumed during the day',
    ),
  ];

  return candidates
      .where((f) => f.date.isAfter(now))
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date))
    ..take(3).toList();
}

/// Approximate next Ekadashi — occurs twice a month (every ~15 days)
DateTime _nextEkadashi(DateTime from) {
  final approxEkadashi = DateTime(from.year, from.month, 11);
  if (approxEkadashi.isAfter(from)) return approxEkadashi;
  final second = DateTime(from.year, from.month, 26);
  if (second.isAfter(from)) return second;
  return DateTime(from.year, from.month + 1, 11);
}

// ── Fasting Actions ───────────────────────────────────────────────────────────

class FastingActions {
  final Ref _ref;
  FastingActions(this._ref);

  SupabaseClient get _supabase => _ref.read(supabaseProvider);

  Future<FastSession> startFast({
    required FastingType type,
    double? customTargetHours,
  }) async {
    final authUser = _ref.read(authProvider).value;
    if (authUser == null) throw Exception('Not authenticated');

    // End any currently active fast first
    await _supabase
        .from('fasting_logs')
        .update({'is_active': false, 'ended_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', authUser.id)
        .eq('is_active', true);

    final session = FastSession(
      type: type,
      startTime: DateTime.now(),
      isActive: true,
      customTargetHours: customTargetHours,
    );

    final data = await _supabase
        .from('fasting_logs')
        .insert({
          'user_id': authUser.id,
          ...session.toJson(),
        })
        .select()
        .single();

    // Invalidate the active fast provider so the UI refreshes
    _ref.invalidate(activeFastProvider);

    return FastSession.fromJson(data);
  }

  Future<void> endFast(String sessionId) async {
    final authUser = _ref.read(authProvider).value;
    if (authUser == null) throw Exception('Not authenticated');

    await _supabase
        .from('fasting_logs')
        .update({
          'is_active': false,
          'ended_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', sessionId)
        .eq('user_id', authUser.id);

    _ref.invalidate(activeFastProvider);
  }
}

final fastingActionsProvider = Provider<FastingActions>((ref) {
  return FastingActions(ref);
});
