import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/family_member.dart';

// ── Raw Supabase data ─────────────────────────────────────────────────────────

/// Fetches all family members belonging to the current authenticated user.
/// Auto-disposes when no longer watched to avoid stale data.
final familyMembersProvider =
    FutureProvider.autoDispose<List<FamilyMember>>((ref) async {
  final authUser = ref.watch(authProvider).value;
  if (authUser == null) return [];

  final supabase = ref.watch(supabaseProvider);
  final rows = await supabase
      .from('family_members')
      .select()
      .eq('owner_id', authUser.id)
      .order('created_at', ascending: true);

  return (rows as List)
      .cast<Map<String, dynamic>>()
      .map(FamilyMember.fromJson)
      .toList();
});

// ── Active member selection ────────────────────────────────────────────────────

/// Holds whichever family member is currently being tracked.
/// `null` means the account owner (self) is being tracked.
final activeFamilyMemberProvider = StateProvider<FamilyMember?>((ref) => null);

// ── Derived: total family calories ────────────────────────────────────────────

/// Sum of estimated daily calories across all family members.
/// Used in the "Cook for X people" section.
final familyTotalCaloriesProvider = Provider<AsyncValue<int>>((ref) {
  final membersAsync = ref.watch(familyMembersProvider);
  return membersAsync.whenData(
    (members) => members.fold(0, (sum, m) => sum + m.estimatedCalories),
  );
});

// ── Actions ────────────────────────────────────────────────────────────────────

/// Exposes all mutating operations on the family_members table.
final familyActionsProvider = Provider<FamilyActions>((ref) => FamilyActions(ref));

class FamilyActions {
  final Ref _ref;
  FamilyActions(this._ref);

  SupabaseClient get _supabase => _ref.read(supabaseProvider);

  String? get _ownerId => _ref.read(authProvider).value?.id;

  /// Inserts a new member row. Refreshes the member list on success.
  Future<void> addMember(FamilyMember member) async {
    final ownerId = _ownerId;
    if (ownerId == null) throw Exception('Not authenticated');

    final payload = member.copyWith(ownerId: ownerId).toJson()
      ..remove('id');

    await _supabase.from('family_members').insert(payload);
    _ref.invalidate(familyMembersProvider);
  }

  /// Updates an existing member row identified by [member.id].
  Future<void> updateMember(FamilyMember member) async {
    if (member.id == null) throw Exception('Member has no id');

    await _supabase
        .from('family_members')
        .update(member.toJson())
        .eq('id', member.id!);

    _ref.invalidate(familyMembersProvider);
  }

  /// Hard-deletes a member row by [memberId].
  /// If the deleted member was active, resets the active selection to self.
  Future<void> deleteMember(String memberId) async {
    await _supabase
        .from('family_members')
        .delete()
        .eq('id', memberId);

    // If this was the active member, revert to self.
    final active = _ref.read(activeFamilyMemberProvider);
    if (active?.id == memberId) {
      _ref.read(activeFamilyMemberProvider.notifier).state = null;
    }

    _ref.invalidate(familyMembersProvider);
  }

  /// Sets the currently tracked profile.
  /// Pass `null` to revert to the account owner (self).
  Future<void> setActiveMember(FamilyMember? member) async {
    _ref.read(activeFamilyMemberProvider.notifier).state = member;
  }
}
