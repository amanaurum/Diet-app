import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../providers/auth_provider.dart';

/// Splash screen with logo animation.
/// Auto-navigates: authenticated → Home, no profile → Onboarding, guest → Login.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _taglineOpacity;
  late Animation<double> _buttonOpacity;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController,
        curve: const Interval(0, 0.5, curve: Curves.easeIn)),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController,
        curve: const Interval(0, 0.6, curve: Curves.easeIn)),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.decelerate));
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeIn)),
    );
    _buttonOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn)),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _textController.forward();
    // Check auth state after animation
    await Future.delayed(const Duration(milliseconds: 800));
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    if (!mounted) return;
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
      loading: () {
        // Wait a bit more for auth to resolve
        Future.delayed(const Duration(milliseconds: 500), _checkAuthAndNavigate);
      },
      error: (_, __) => context.go(AppRoutes.login),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.warmGradient),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative mandala background
              Positioned(
                top: MediaQuery.of(context).size.height * 0.15,
                left: MediaQuery.of(context).size.width / 2 - 160,
                child: Opacity(
                  opacity: 0.04,
                  child: Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.saffron500, width: 40),
                    ),
                  ),
                ),
              ),
              // Main content
              Column(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo
                        AnimatedBuilder(
                          animation: _logoController,
                          builder: (_, __) => Opacity(
                            opacity: _logoOpacity.value,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: _ThaliLogo(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // App name + tagline
                        AnimatedBuilder(
                          animation: _textController,
                          builder: (_, __) => SlideTransition(
                            position: _textSlide,
                            child: Column(
                              children: [
                                Opacity(
                                  opacity: _textOpacity.value,
                                  child: const Text(
                                    'Thali',
                                    style: AppTypography.displayXL,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Opacity(
                                  opacity: _taglineOpacity.value,
                                  child: Text(
                                    'Your complete Indian nutrition guide',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.neutral500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // CTA buttons
                  AnimatedBuilder(
                    animation: _textController,
                    builder: (_, __) => Opacity(
                      opacity: _buttonOpacity.value,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                        child: Column(
                          children: [
                            _SplashCTA(
                              label: 'Get Started',
                              onTap: () => context.go(AppRoutes.login),
                              isPrimary: true,
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () => context.go(AppRoutes.login),
                              child: Text(
                                'I already have an account',
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.saffron500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThaliLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Thali logo: stylized plate with a diya flame
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        gradient: AppColors.saffronGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x40F4880A),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '🍽️',
          style: TextStyle(fontSize: 40),
        ),
      ),
    );
  }
}

class _SplashCTA extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _SplashCTA({
    required this.label, required this.onTap, this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: isPrimary ? AppColors.saffronGradient : null,
          color: isPrimary ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: isPrimary ? const [
            BoxShadow(
              color: Color(0x33F4880A),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ] : null,
        ),
        child: Center(
          child: Text(
            label,
            style: AppTypography.labelLg.copyWith(
              color: isPrimary ? Colors.white : AppColors.saffron500,
            ),
          ),
        ),
      ),
    );
  }
}
