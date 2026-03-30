import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/models/user_profile.dart';
import '../../auth/providers/auth_provider.dart';

/// Mutable onboarding form state (collected across 5 steps).
class OnboardingState {
  final int currentStep;       // 0–4
  final bool isSubmitting;
  final String? errorMessage;

  // Step 1 — About you
  final String fullName;
  final int age;
  final String gender;         // 'male' | 'female' | 'other'

  // Step 2 — Body metrics
  final double heightCm;
  final double currentWeightKg;
  final double? targetWeightKg;

  // Step 3 — Goals
  final String goal;           // 'lose_weight' | 'gain_muscle' | 'maintain'
  final String activityLevel;

  // Step 4 — Diet
  final String dietPreference;
  final String region;
  final List<String> medicalConditions;

  // Step 5 — Health conditions (new)
  final Set<String> healthConditions;

  const OnboardingState({
    this.currentStep = 0,
    this.isSubmitting = false,
    this.errorMessage,
    this.fullName = '',
    this.age = 25,
    this.gender = 'male',
    this.heightCm = 165,
    this.currentWeightKg = 70,
    this.targetWeightKg,
    this.goal = 'lose_weight',
    this.activityLevel = 'lightly_active',
    this.dietPreference = 'vegetarian',
    this.region = 'north',
    this.medicalConditions = const [],
    this.healthConditions = const {},
  });

  OnboardingState copyWith({
    int? currentStep,
    bool? isSubmitting,
    String? errorMessage,
    String? fullName,
    int? age,
    String? gender,
    double? heightCm,
    double? currentWeightKg,
    double? targetWeightKg,
    String? goal,
    String? activityLevel,
    String? dietPreference,
    String? region,
    List<String>? medicalConditions,
    Set<String>? healthConditions,
  }) => OnboardingState(
    currentStep:       currentStep       ?? this.currentStep,
    isSubmitting:      isSubmitting      ?? this.isSubmitting,
    errorMessage:      errorMessage,     // null clears the error
    fullName:          fullName          ?? this.fullName,
    age:               age               ?? this.age,
    gender:            gender            ?? this.gender,
    heightCm:          heightCm          ?? this.heightCm,
    currentWeightKg:   currentWeightKg   ?? this.currentWeightKg,
    targetWeightKg:    targetWeightKg    ?? this.targetWeightKg,
    goal:              goal              ?? this.goal,
    activityLevel:     activityLevel     ?? this.activityLevel,
    dietPreference:    dietPreference    ?? this.dietPreference,
    region:            region            ?? this.region,
    medicalConditions: medicalConditions ?? this.medicalConditions,
    healthConditions:  healthConditions  ?? this.healthConditions,
  );

  bool get isStep1Valid => fullName.trim().length >= 2;
  bool get isStep2Valid => heightCm >= 100 && heightCm <= 250 && currentWeightKg >= 30;
  bool get isStep3Valid => goal.isNotEmpty && activityLevel.isNotEmpty;
  bool get isStep4Valid => dietPreference.isNotEmpty && region.isNotEmpty;

  // Step 5 — Health conditions are optional, always valid
  bool get isStep5Valid => true;

  bool get isCurrentStepValid => switch (currentStep) {
    0 => isStep1Valid,
    1 => isStep2Valid,
    2 => isStep3Valid,
    3 => isStep4Valid,
    4 => isStep5Valid,
    _ => false,
  };

  /// Merged health conditions list for Supabase save
  /// Combines the Step 4 medicalConditions chips and the Step 5 health condition toggles.
  List<String> get mergedHealthConditions {
    final all = <String>{
      ...medicalConditions,
      ...healthConditions,
    };
    return all.toList();
  }

  /// Build the final UserProfile with calculated BMR/TDEE.
  UserProfile buildProfile(String userId, String? phone, String? email) {
    final profile = UserProfile(
      id:               userId,
      phone:            phone,
      email:            email,
      fullName:         fullName.trim(),
      age:              age,
      gender:           gender,
      heightCm:         heightCm,
      currentWeightKg:  currentWeightKg,
      targetWeightKg:   targetWeightKg,
      activityLevel:    activityLevel,
      dietPreference:   dietPreference,
      region:           region,
      goal:             goal,
      medicalConditions: mergedHealthConditions,
      createdAt:        DateTime.now(),
    );
    return profile.withRecalculatedTargets();
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final SupabaseClient _supabase;
  final Ref _ref;

  OnboardingNotifier(this._supabase, this._ref) : super(const OnboardingState());

  void nextStep() {
    if (state.currentStep < 4) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void prevStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void update(OnboardingState Function(OnboardingState) updater) {
    state = updater(state);
  }

  Future<bool> submit() async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final authUser = _ref.read(authProvider).value;
      if (authUser == null) throw Exception('Not authenticated');

      final profile = state.buildProfile(authUser.id, authUser.phone, authUser.email);
      await _supabase.from('users').upsert(profile.toJson());
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier(
    ref.watch(supabaseProvider),
    ref,
  );
});
