import 'package:flutter/material.dart';
import 'colors.dart';

/// Thali typography system — Plus Jakarta Sans, dark-first.
/// Bold headings, dominant numbers, clean body text.
class AppTypography {
  AppTypography._();

  static const String _fontFamily = 'PlusJakartaSans';

  // ── Display (Hero text) ──────────────────────────────────────────────────
  static const TextStyle displayXL = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1.5,
    height: 1.15,
  );

  static const TextStyle displayLg = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -1.0,
    height: 1.2,
  );

  // ── Headings ─────────────────────────────────────────────────────────────
  static const TextStyle headingXL = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static const TextStyle headingLg = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle headingMd = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.35,
  );

  // ── Body ─────────────────────────────────────────────────────────────────
  static const TextStyle bodyLg = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
    height: 1.45,
  );

  // ── Labels ───────────────────────────────────────────────────────────────
  static const TextStyle labelLg = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.2,
    height: 1.4,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.2,
    height: 1.4,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    letterSpacing: 0.3,
    height: 1.4,
  );

  // ── Numbers (BIG + Dominant) ─────────────────────────────────────────────
  static const TextStyle numericHero = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 52,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -2.0,
    height: 1.0,
  );

  static const TextStyle numericXL = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1.5,
    height: 1.05,
  );

  static const TextStyle numericLg = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.1,
  );

  static const TextStyle numericMd = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.15,
  );

  static const TextStyle numericSm = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  // ── Glow Text Helper ─────────────────────────────────────────────────────
  /// Wrap any text style with a neon glow effect via shadows.
  static TextStyle withGlow(TextStyle style, {Color? color, double blur = 8}) {
    final glowColor = color ?? AppColors.neon500;
    return style.copyWith(
      shadows: [
        Shadow(color: glowColor.withValues(alpha: 0.6), blurRadius: blur),
        Shadow(color: glowColor.withValues(alpha: 0.3), blurRadius: blur * 2),
      ],
    );
  }

  /// Build TextTheme for Material 3 integration.
  static TextTheme get textTheme => const TextTheme(
    displayLarge:  displayXL,
    displayMedium: displayLg,
    headlineLarge: headingXL,
    headlineMedium: headingLg,
    headlineSmall: headingMd,
    bodyLarge:   bodyLg,
    bodyMedium:  bodyMd,
    bodySmall:   bodySm,
    labelLarge:  labelLg,
    labelMedium: labelMd,
    labelSmall:  labelSm,
  );
}
