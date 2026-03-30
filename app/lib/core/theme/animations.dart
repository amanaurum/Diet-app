import 'package:flutter/physics.dart';
import 'package:flutter/animation.dart';

/// Centralized animation constants for consistent motion across the app.
///
/// Motion philosophy: Everything feels alive, fluid, and responsive.
/// Inspired by Apple Fitness + WHOOP analytics.
class AppAnimations {
  AppAnimations._();

  // ── Durations ────────────────────────────────────────────────────────────
  static const Duration instant    = Duration(milliseconds: 80);
  static const Duration fast       = Duration(milliseconds: 150);
  static const Duration normal     = Duration(milliseconds: 250);
  static const Duration smooth     = Duration(milliseconds: 400);
  static const Duration slow       = Duration(milliseconds: 600);
  static const Duration ring       = Duration(milliseconds: 1200);
  static const Duration countUp    = Duration(milliseconds: 800);
  static const Duration celebration = Duration(milliseconds: 1500);
  static const Duration pageTransition = Duration(milliseconds: 300);

  // ── Curves ───────────────────────────────────────────────────────────────
  static const Curve spring     = Curves.elasticOut;
  static const Curve decelerate = Curves.easeOutCubic;
  static const Curve accelerate = Curves.easeInCubic;
  static const Curve smooth_    = Curves.easeInOutCubic;
  static const Curve sharp      = Curves.easeOutExpo;
  static const Curve bounce     = Curves.bounceOut;
  static const Curve overshoot  = Curves.easeOutBack;

  // ── Spring Simulations ───────────────────────────────────────────────────
  /// For button press (quick, snappy)
  static SpringDescription get buttonSpring => const SpringDescription(
    mass: 1.0,
    stiffness: 600,
    damping: 20,
  );

  /// For card interactions (gentle, smooth)
  static SpringDescription get cardSpring => const SpringDescription(
    mass: 1.0,
    stiffness: 300,
    damping: 25,
  );

  /// For page transitions (fluid, natural)
  static SpringDescription get pageSpring => const SpringDescription(
    mass: 1.0,
    stiffness: 200,
    damping: 30,
  );

  // ── Stagger Delays ──────────────────────────────────────────────────────
  /// Delay between staggered list items
  static const Duration staggerDelay = Duration(milliseconds: 50);

  /// Calculate stagger delay for item at index
  static Duration staggerFor(int index) =>
      Duration(milliseconds: 50 * index);

  // ── Scale Values ─────────────────────────────────────────────────────────
  static const double pressScale = 0.95;    // button press
  static const double tapScale = 0.97;      // card tap
  static const double bounceScale = 1.05;   // celebration bounce
}
