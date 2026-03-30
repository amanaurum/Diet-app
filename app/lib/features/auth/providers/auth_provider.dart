import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import '../models/auth_user.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

/// Stream-based auth state — rebuilds whenever Supabase auth changes.
final authProvider = StreamProvider<AuthUser?>((ref) {
  final supabase = ref.watch(supabaseProvider);

  return supabase.auth.onAuthStateChange.asyncMap((event) async {
    final user = event.session?.user;
    if (user == null) return null;

    // Check if user has completed onboarding (profile exists)
    final profile = await supabase
        .from('users')
        .select('id, full_name')
        .eq('id', user.id)
        .maybeSingle();

    return AuthUser(
      id: user.id,
      phone: user.phone,
      email: user.email,
      hasCompletedOnboarding: profile != null,
    );
  });
});

/// Auth actions — sign up, sign in, sign out.
class AuthActions {
  final SupabaseClient _supabase;
  AuthActions(this._supabase);

  Future<void> signUp({required String email, required String password}) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );
    if (response.user == null) {
      throw Exception('Sign up failed. Please try again.');
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> sendOtp(String phone) async {
    await _supabase.auth.signInWithOtp(phone: phone);
  }

  Future<bool> verifyOtp({required String phone, required String otp}) async {
    final response = await _supabase.auth.verifyOTP(
      phone: phone,
      token: otp,
      type: OtpType.sms,
    );
    return response.user != null;
  }

  Future<void> signOut() => _supabase.auth.signOut();
}

final authActionsProvider = Provider<AuthActions>((ref) {
  return AuthActions(ref.watch(supabaseProvider));
});
