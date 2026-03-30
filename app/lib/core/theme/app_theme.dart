import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'colors.dart';
import 'typography.dart';

/// Thali app theme — Dark-first premium design.
class AppTheme {
  AppTheme._();

  // ── Border Radius Tokens ─────────────────────────────────────────────────
  static const double radiusSm  = 8.0;
  static const double radiusMd  = 12.0;
  static const double radiusLg  = 16.0;
  static const double radiusXL  = 20.0;
  static const double radius2XL = 24.0;
  static const double radius3XL = 32.0;
  static const double radiusFull = 999.0;

  // ════════════════════════════════════════════════════════════════════════
  // DARK THEME (DEFAULT — Premium)
  // ════════════════════════════════════════════════════════════════════════
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.neon500,
      onPrimary: AppColors.surface0,
      secondary: AppColors.electric500,
      onSecondary: Colors.white,
      tertiary: AppColors.saffron500,
      surface: AppColors.surface100,
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surface200,
      error: AppColors.error500,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.surface50,
    textTheme: AppTypography.textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: AppTypography.headingMd,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface100,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLg),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.neon500,
        foregroundColor: AppColors.surface0,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        textStyle: AppTypography.labelLg.copyWith(
          color: AppColors.surface0,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.neon500,
        side: const BorderSide(color: AppColors.neon500, width: 1.5),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        textStyle: AppTypography.labelLg,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface200,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.surface500),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.surface500),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.neon500, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.error500),
      ),
      labelStyle: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
      hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textDisabled),
      floatingLabelStyle: AppTypography.labelSm.copyWith(color: AppColors.neon500),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface200,
      selectedColor: AppColors.neon500,
      labelStyle: AppTypography.labelMd,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusFull),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.surface500,
      thickness: 1,
      space: 1,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface100,
      selectedItemColor: AppColors.neon500,
      unselectedItemColor: AppColors.textTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surface300,
      contentTextStyle: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMd),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.neon500,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface200,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius2XL),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );

  // ════════════════════════════════════════════════════════════════════════
  // LIGHT THEME (Legacy — for users who prefer it)
  // ════════════════════════════════════════════════════════════════════════
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColors.neon600,
      onPrimary: Colors.white,
      secondary: AppColors.electric500,
      onSecondary: Colors.white,
      tertiary: AppColors.saffron500,
      surface: Colors.white,
      onSurface: AppColors.neutral900,
      surfaceContainerHighest: AppColors.neutral50,
      error: AppColors.error500,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.neutral50,
    textTheme: AppTypography.textTheme.apply(
      bodyColor: AppColors.neutral900,
      displayColor: AppColors.neutral900,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: AppTypography.headingMd,
      iconTheme: IconThemeData(color: AppColors.neutral900),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLg),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.neon600,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        textStyle: AppTypography.labelLg,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.neon600,
        side: const BorderSide(color: AppColors.neon600, width: 1.5),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        textStyle: AppTypography.labelLg,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.neutral50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.neutral100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.neutral100),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.neon600, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: const BorderSide(color: AppColors.error500),
      ),
      labelStyle: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
      hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.neutral300),
      floatingLabelStyle: AppTypography.labelSm.copyWith(color: AppColors.neon600),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.neon50,
      selectedColor: AppColors.neon600,
      labelStyle: AppTypography.labelMd,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusFull),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.neutral100,
      thickness: 1,
      space: 1,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.neon600,
      unselectedItemColor: AppColors.neutral300,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.neutral900,
      contentTextStyle: AppTypography.bodyMd.copyWith(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMd),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.neon600,
    ),
  );
}
