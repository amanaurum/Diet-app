import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/animations.dart';

import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/onboarding/screens/plan_summary_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/meals/screens/meal_log_screen.dart';
import '../../features/meals/screens/scan_result_screen.dart';
import '../../features/meals/screens/food_search_screen.dart';
import '../../features/meals/screens/barcode_scanner_screen.dart';
import '../../features/water/screens/water_screen.dart';
import '../../features/progress/screens/progress_screen.dart';
import '../../features/progress/screens/measurements_screen.dart';
import '../../features/meal_plan/screens/meal_plan_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/health_conditions_screen.dart';
import '../../features/coach/screens/coach_screen.dart';
import '../../features/recipes/screens/recipe_list_screen.dart';
import '../../features/recipes/screens/recipe_builder_screen.dart';
import '../../features/exercise/screens/exercise_screen.dart';
import '../../features/fasting/screens/fasting_screen.dart';
import '../../features/lab_reports/screens/lab_reports_screen.dart';
import '../../features/festivals/screens/festivals_screen.dart';
import '../../features/ar_scanner/screens/portion_scanner_screen.dart';
import '../../features/ar_scanner/screens/portion_result_screen.dart';
import '../../features/family/screens/family_screen.dart';
import '../../features/family/screens/add_family_member_screen.dart';
import '../../features/family/screens/family_meal_plan_screen.dart';
import '../../features/family/models/family_member.dart';
import '../../features/oil_tracker/screens/oil_tracker_screen.dart';
import '../../features/chai_calculator/screens/chai_calculator_screen.dart';
import '../../features/voice_log/screens/voice_log_screen.dart';
import '../../features/cgm/screens/cgm_screen.dart';
import '../../features/community/screens/community_recipes_screen.dart';
import '../../features/wearables/screens/wearables_screen.dart';
import '../../features/marketplace/screens/marketplace_screen.dart';
import '../../features/body_scan/screens/body_scan_screen.dart';
import '../../features/gym_scanner/screens/gym_scanner_screen.dart';
import '../../features/wellness/screens/wellness_screen.dart';
import '../../features/gamification/screens/achievements_screen.dart';
import '../../features/social/screens/leaderboard_screen.dart';
import '../shell/main_shell.dart';
import '../../features/auth/providers/auth_provider.dart';

/// All named routes in the app.
class AppRoutes {
  // Auth
  static const splash           = '/';
  static const login            = '/login';
  static const onboarding       = '/onboarding';
  static const planSummary      = '/plan-summary';

  // Main shell tabs
  static const home             = '/home';
  static const mealPlan         = '/plan';
  static const water            = '/water';
  static const progress         = '/progress';
  static const profile          = '/profile';

  // Meal flows
  static const mealLog          = '/meal-log';
  static const scanResult       = '/scan-result';
  static const foodSearch       = '/food-search';
  static const barcodeScanner   = '/barcode';

  // New features
  static const coach            = '/coach';
  static const recipes          = '/recipes';
  static const recipeNew        = '/recipes/new';
  static const exercise         = '/exercise';
  static const fasting          = '/fasting';
  static const labReports       = '/lab-reports';
  static const measurements     = '/measurements';
  static const festivals        = '/festivals';
  static const healthConditions = '/health-conditions';

  // AR / Portion Scanner
  static const portionScanner  = '/portion-scanner';
  static const portionResult   = '/portion-result';

  // Family Mode
  static const family          = '/family';
  static const familyAddMember = '/family/add';
  static const familyMealPlan  = '/family/meal-plan';

  // Phase 1 & 2
  static const oilTracker      = '/oil-tracker';
  static const chaiCalculator  = '/chai-calculator';

  // Phase 4
  static const voiceLog        = '/voice-log';
  static const cgm             = '/cgm';

  // Phase 5
  static const communityRecipes = '/community-recipes';
  static const wearables       = '/wearables';
  static const marketplace     = '/marketplace';

  // Phase 6
  static const bodyScan        = '/body-scan';
  static const gymScanner      = '/gym-scanner';

  // Wellness
  static const wellness        = '/wellness';

  // Gamification
  static const achievements    = '/achievements';

  // Social
  static const leaderboard     = '/leaderboard';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final location = state.matchedLocation;

      return authState.when(
        loading: () => null,
        error: (_, __) => AppRoutes.login,
        data: (user) {
          final isOnAuth = location == AppRoutes.login || location == AppRoutes.splash;
          if (user == null) return isOnAuth ? null : AppRoutes.login;
          if (!user.hasCompletedOnboarding) {
            if (location == AppRoutes.onboarding || location == AppRoutes.planSummary) return null;
            return AppRoutes.onboarding;
          }
          if (isOnAuth) return AppRoutes.home;
          return null;
        },
      );
    },
    routes: [
      GoRoute(path: AppRoutes.splash,      builder: (_, __) => const SplashScreen()),
      GoRoute(path: AppRoutes.login,       builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.onboarding,  builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.planSummary, builder: (_, __) => const PlanSummaryScreen()),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home,     builder: (_, __) => const HomeScreen()),
          GoRoute(path: AppRoutes.mealPlan, builder: (_, __) => const MealPlanScreen()),
          GoRoute(path: AppRoutes.water,    builder: (_, __) => const WaterScreen()),
          GoRoute(path: AppRoutes.progress, builder: (_, __) => const ProgressScreen()),
          GoRoute(path: AppRoutes.profile,  builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Meal flows (with premium transitions)
      GoRoute(
        path: AppRoutes.mealLog,
        pageBuilder: (_, state) => _fadeSlideTransition(state: state, child: const MealLogScreen()),
      ),
      GoRoute(
        path: AppRoutes.scanResult,
        pageBuilder: (_, state) => _fadeSlideTransition(
          state: state,
          child: ScanResultScreen(scanData: state.extra as Map<String, dynamic>? ?? {}),
        ),
      ),
      GoRoute(
        path: AppRoutes.foodSearch,
        pageBuilder: (_, state) => _fadeSlideTransition(
          state: state,
          child: FoodSearchScreen(mealType: state.extra as String? ?? 'lunch'),
        ),
      ),
      GoRoute(
        path: AppRoutes.barcodeScanner,
        pageBuilder: (_, state) => _fadeSlideTransition(
          state: state,
          child: BarcodeScannerScreen(mealType: state.extra as String? ?? 'lunch'),
        ),
      ),

      // Feature screens (with premium transitions)
      GoRoute(path: AppRoutes.coach,            pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const CoachScreen())),
      GoRoute(path: AppRoutes.recipes,          pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const RecipeListScreen())),
      GoRoute(path: AppRoutes.recipeNew,        pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const RecipeBuilderScreen())),
      GoRoute(path: AppRoutes.exercise,         pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const ExerciseScreen())),
      GoRoute(path: AppRoutes.fasting,          pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const FastingScreen())),
      GoRoute(path: AppRoutes.labReports,       pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const LabReportsScreen())),
      GoRoute(path: AppRoutes.measurements,     pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const MeasurementsScreen())),
      GoRoute(path: AppRoutes.festivals,        pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const FestivalsScreen())),
      GoRoute(path: AppRoutes.healthConditions, pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const HealthConditionsScreen())),

      // Family Mode
      GoRoute(path: AppRoutes.family, pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const FamilyScreen())),
      GoRoute(
        path: AppRoutes.familyAddMember,
        pageBuilder: (_, state) => _fadeSlideTransition(
          state: state,
          child: AddFamilyMemberScreen(editMember: state.extra as FamilyMember?),
        ),
      ),
      GoRoute(
        path: AppRoutes.familyMealPlan,
        pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const FamilyMealPlanScreen()),
      ),

      // Oil Tracker & Chai Calculator
      GoRoute(path: AppRoutes.oilTracker,     pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const OilTrackerScreen())),
      GoRoute(path: AppRoutes.chaiCalculator, pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const ChaiCalculatorScreen())),

      // Phase 4
      GoRoute(path: AppRoutes.voiceLog,        pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const VoiceLogScreen())),
      GoRoute(path: AppRoutes.cgm,             pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const CgmScreen())),

      // Phase 5
      GoRoute(path: AppRoutes.communityRecipes, pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const CommunityRecipesScreen())),
      GoRoute(path: AppRoutes.wearables,       pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const WearablesScreen())),
      GoRoute(path: AppRoutes.marketplace,     pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const MarketplaceScreen())),

      // Phase 6
      GoRoute(path: AppRoutes.bodyScan,        pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const BodyScanScreen())),
      GoRoute(path: AppRoutes.gymScanner,      pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const GymScannerScreen())),

      // Wellness
      GoRoute(path: AppRoutes.wellness,        pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const WellnessScreen())),

      // Gamification
      GoRoute(path: AppRoutes.achievements,    pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const AchievementsScreen())),

      // Social
      GoRoute(path: AppRoutes.leaderboard,     pageBuilder: (_, s) => _fadeSlideTransition(state: s, child: const LeaderboardScreen())),

      // AR / Portion Scanner
      GoRoute(
        path: AppRoutes.portionScanner,
        pageBuilder: (_, state) => _fadeSlideTransition(
          state: state,
          child: PortionScannerScreen(mealType: state.extra as String? ?? 'lunch'),
        ),
      ),
      GoRoute(
        path: AppRoutes.portionResult,
        pageBuilder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return _fadeSlideTransition(
            state: state,
            child: PortionResultScreen(
              result: extra['result'] as PortionScanResult,
              mealType: extra['meal_type'] as String? ?? 'lunch',
              capturedImageBytes: extra['image_bytes'] as Uint8List?,
            ),
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Route not found: ${state.uri}')),
    ),
  );

  ref.listen(authProvider, (_, __) => router.refresh());
  return router;
});

/// Fluid slide-up + fade page transition for premium feel.
CustomTransitionPage<T> _fadeSlideTransition<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppAnimations.pageTransition,
    reverseTransitionDuration: AppAnimations.pageTransition,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.04),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      ));
      return FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}
