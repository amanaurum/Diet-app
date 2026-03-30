/// Lightweight auth user model — just what we need to decide routing.
class AuthUser {
  final String id;
  final String? phone;
  final String? email;
  final bool hasCompletedOnboarding;

  const AuthUser({
    required this.id,
    this.phone,
    this.email,
    this.hasCompletedOnboarding = false,
  });
}
