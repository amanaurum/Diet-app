import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String get _email => _emailController.text.trim();
  String get _password => _passwordController.text;

  bool get _isEmailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email);

  bool get _isFormValid => _isEmailValid && _password.length >= 6;

  Future<void> _submit() async {
    if (!_isFormValid) {
      setState(() {
        if (!_isEmailValid) {
          _error = 'Enter a valid email address';
        } else {
          _error = 'Password must be at least 6 characters';
        }
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final actions = ref.read(authActionsProvider);
      if (_isSignUp) {
        await actions.signUp(email: _email, password: _password);
      } else {
        await actions.signIn(email: _email, password: _password);
      }
      // Navigation is handled by the auth stream in app_router / splash_screen
    } on Exception catch (e) {
      final msg = e.toString();
      if (mounted) {
        setState(() {
          if (msg.contains('Invalid login credentials')) {
            _error = 'Incorrect email or password';
          } else if (msg.contains('already registered')) {
            _error = 'An account with this email already exists';
          } else if (msg.contains('Email not confirmed')) {
            _error = 'Please confirm your email before signing in';
          } else {
            _error = _isSignUp
                ? 'Could not create account. Try again.'
                : 'Sign in failed. Check your credentials.';
          }
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 48),
                      _BrandMark(),
                      const SizedBox(height: 40),
                      Text(
                        _isSignUp ? 'Create your account' : 'Welcome back',
                        style: AppTypography.displayLg,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your personalized Indian nutrition guide',
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.neutral500),
                      ),
                      const SizedBox(height: 40),
                      // Email field
                      _FieldLabel('Email address'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        onChanged: (_) => setState(() => _error = null),
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.neutral900),
                        decoration: _inputDecoration(
                          hint: 'you@example.com',
                          error: (!_isEmailValid && _email.isNotEmpty)
                              ? null
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Password field
                      _FieldLabel('Password'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() => _error = null),
                        onSubmitted: (_) => _submit(),
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.neutral900),
                        decoration: _inputDecoration(
                          hint: _isSignUp
                              ? 'At least 6 characters'
                              : 'Your password',
                          suffix: GestureDetector(
                            onTap: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            child: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.neutral400,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          style: AppTypography.bodySm
                              .copyWith(color: AppColors.error500),
                        ),
                      ],
                      const SizedBox(height: 24),
                      ThaliButton(
                        label: _isSignUp ? 'Create Account' : 'Sign In',
                        onTap: _isFormValid ? _submit : null,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 24),
                      // Toggle sign in / sign up
                      Center(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _isSignUp = !_isSignUp;
                            _error = null;
                          }),
                          child: Text.rich(
                            TextSpan(
                              text: _isSignUp
                                  ? 'Already have an account? '
                                  : "Don't have an account? ",
                              style: AppTypography.bodyMd
                                  .copyWith(color: AppColors.neutral500),
                              children: [
                                TextSpan(
                                  text: _isSignUp ? 'Sign In' : 'Sign Up',
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.saffron500,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Terms
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Text.rich(
                  TextSpan(
                    text: 'By continuing, you agree to our ',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.neutral400),
                    children: [
                      TextSpan(
                        text: 'Terms of Service',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.saffron500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.saffron500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? suffix,
    String? error,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          AppTypography.bodyMd.copyWith(color: AppColors.neutral300),
      errorText: error,
      suffixIcon: suffix != null
          ? Padding(
              padding: const EdgeInsets.only(right: 14),
              child: suffix,
            )
          : null,
      suffixIconConstraints: const BoxConstraints(),
      filled: true,
      fillColor: AppColors.neutral50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.neutral100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.neutral100),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.saffron500, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error500),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.labelMd.copyWith(color: AppColors.neutral700),
    );
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        gradient: AppColors.saffronGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: Color(0x33F4880A),
              blurRadius: 16,
              offset: Offset(0, 6)),
        ],
      ),
      child: const Center(
          child: Text('🍽️', style: TextStyle(fontSize: 28))),
    );
  }
}
