import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../../shared/widgets/thali_input.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  String _otp = '';
  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;
  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown == 0) {
        t.cancel();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  Future<void> _resendOtp() async {
    try {
      await ref.read(authActionsProvider).sendOtp(widget.phone);
      _startCountdown();
      setState(() { _hasError = false; _errorMessage = null; });
    } catch (_) {
      setState(() => _errorMessage = 'Failed to resend OTP');
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) return;
    setState(() { _isLoading = true; _hasError = false; _errorMessage = null; });
    try {
      final success = await ref.read(authActionsProvider).verifyOtp(
        phone: widget.phone,
        otp: _otp,
      );
      if (!mounted) return;
      if (success) {
        // authProvider stream will fire and handle routing via splash/redirect logic.
        // We manually navigate to the correct route after verifying.
        final authState = ref.read(authProvider);
        authState.when(
          data: (user) {
            if (user == null) {
              context.go(AppRoutes.login);
            } else if (!user.hasCompletedOnboarding) {
              context.go(AppRoutes.onboarding);
            } else {
              context.go(AppRoutes.home);
            }
          },
          loading: () => context.go(AppRoutes.onboarding),
          error: (_, __) => context.go(AppRoutes.login),
        );
      } else {
        setState(() { _hasError = true; _errorMessage = 'Incorrect OTP. Please try again.'; });
      }
    } catch (e) {
      setState(() { _hasError = true; _errorMessage = 'Verification failed. Please try again.'; });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _maskedPhone {
    if (widget.phone.length >= 10) {
      return '+91 ${widget.phone.substring(0, 2)}••••${widget.phone.substring(widget.phone.length - 4)}';
    }
    return '+91 ${widget.phone}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.neutral700),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text('Verify your number', style: AppTypography.displayLg),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    text: 'We sent a 6-digit OTP to ',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                    children: [
                      TextSpan(
                        text: _maskedPhone,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.neutral800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                // OTP Input
                OtpInput(
                  onCompleted: (otp) {
                    _otp = otp;
                    _verifyOtp();
                  },
                  hasError: _hasError,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    style: AppTypography.bodySm.copyWith(color: AppColors.error500),
                  ),
                ],
                const SizedBox(height: 32),
                // Verify button
                ThaliButton(
                  label: 'Verify OTP',
                  onTap: _otp.length == 6 ? _verifyOtp : null,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 24),
                // Resend countdown
                Center(
                  child: _countdown > 0
                      ? Text.rich(
                          TextSpan(
                            text: 'Resend OTP in ',
                            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                            children: [
                              TextSpan(
                                text: '${_countdown}s',
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.saffron500,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GestureDetector(
                          onTap: _resendOtp,
                          child: Text(
                            'Resend OTP',
                            style: AppTypography.labelMd.copyWith(color: AppColors.saffron500),
                          ),
                        ),
                ),
                const Spacer(),
                // Security note
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline, size: 14, color: AppColors.neutral400),
                      const SizedBox(width: 6),
                      Text(
                        'Secured by Supabase Auth',
                        style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
