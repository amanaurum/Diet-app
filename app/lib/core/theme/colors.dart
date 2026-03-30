import 'package:flutter/material.dart';

/// Thali app color palette — Premium Dark-First Design.
///
/// Primary: Neon green (health + vitality)
/// Accent: Electric blue (tech + intelligence)
/// Heritage: Saffron/Leaf/Turmeric (Indian identity — used as warm accents)
/// Surface: Deep dark backgrounds with glassmorphism
class AppColors {
  AppColors._();

  // ══════════════════════════════════════════════════════════════════════════
  // PRIMARY — Neon Green (health, vitality, success)
  // ══════════════════════════════════════════════════════════════════════════
  static const Color neon50   = Color(0xFFE8FFF0);
  static const Color neon100  = Color(0xFFB9FFCD);
  static const Color neon200  = Color(0xFF7DFFAA);
  static const Color neon300  = Color(0xFF4AFF88);
  static const Color neon400  = Color(0xFF00F266);
  static const Color neon500  = Color(0xFF00E676); // ← Primary CTA
  static const Color neon600  = Color(0xFF00C853);
  static const Color neon700  = Color(0xFF009D40);

  // ══════════════════════════════════════════════════════════════════════════
  // ACCENT — Electric Blue (intelligence, AI, data)
  // ══════════════════════════════════════════════════════════════════════════
  static const Color electric50   = Color(0xFFE3F2FD);
  static const Color electric100  = Color(0xFFBBDEFB);
  static const Color electric200  = Color(0xFF90CAF9);
  static const Color electric300  = Color(0xFF64B5F6);
  static const Color electric400  = Color(0xFF42A5F5);
  static const Color electric500  = Color(0xFF2979FF); // ← Accent
  static const Color electric600  = Color(0xFF2962FF);
  static const Color electric700  = Color(0xFF1A44CC);

  // ══════════════════════════════════════════════════════════════════════════
  // HERITAGE — Indian Identity (warm accents, badges, cultural elements)
  // ══════════════════════════════════════════════════════════════════════════
  // Saffron
  static const Color saffron50  = Color(0xFFFFFAF3);
  static const Color saffron100 = Color(0xFFFEF3E2);
  static const Color saffron200 = Color(0xFFFCDEA8);
  static const Color saffron300 = Color(0xFFFAC06A);
  static const Color saffron400 = Color(0xFFF7A030);
  static const Color saffron500 = Color(0xFFF4880A);
  static const Color saffron600 = Color(0xFFCC7108);
  static const Color saffronDark = Color(0xFFFF9F0A);

  // Leaf Green
  static const Color leaf50  = Color(0xFFF3FBF5);
  static const Color leaf100 = Color(0xFFE8F6ED);
  static const Color leaf400 = Color(0xFF5CB874);
  static const Color leaf500 = Color(0xFF3A9A57);
  static const Color leaf600 = Color(0xFF2D7D46);
  static const Color leafDark = Color(0xFF30D158);

  // Turmeric Yellow
  static const Color turmeric100 = Color(0xFFFBF4DC);
  static const Color turmeric400 = Color(0xFFE8BC3A);
  static const Color turmeric500 = Color(0xFFD4A017);

  // ══════════════════════════════════════════════════════════════════════════
  // SEMANTIC
  // ══════════════════════════════════════════════════════════════════════════
  static const Color error500   = Color(0xFFFF453A);
  static const Color error100   = Color(0xFF3D1518);
  static const Color warning500 = Color(0xFFFFD60A);
  static const Color warning100 = Color(0xFF3D3315);
  static const Color info500    = Color(0xFF0A84FF);
  static const Color info100    = Color(0xFF152A3D);
  static const Color success500 = Color(0xFF00E676);

  // ══════════════════════════════════════════════════════════════════════════
  // SURFACES — Deep Dark
  // ══════════════════════════════════════════════════════════════════════════
  static const Color surface0   = Color(0xFF050508); // deepest background
  static const Color surface50  = Color(0xFF0A0A0F); // scaffold background
  static const Color surface100 = Color(0xFF111118); // card background
  static const Color surface200 = Color(0xFF1A1A24); // elevated card
  static const Color surface300 = Color(0xFF242432); // input/button background
  static const Color surface400 = Color(0xFF2E2E3E); // hover/active state
  static const Color surface500 = Color(0xFF3A3A4A); // borders

  // ══════════════════════════════════════════════════════════════════════════
  // TEXT
  // ══════════════════════════════════════════════════════════════════════════
  static const Color textPrimary   = Color(0xFFF2F2F7);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary  = Color(0xFF636366);
  static const Color textDisabled  = Color(0xFF48484A);

  // ══════════════════════════════════════════════════════════════════════════
  // NEUTRALS (kept for light-mode compat)
  // ══════════════════════════════════════════════════════════════════════════
  static const Color neutral50  = Color(0xFFF5F5F5);
  static const Color neutral100 = Color(0xFFE8E8E8);
  static const Color neutral200 = Color(0xFFD4D4D4);
  static const Color neutral300 = Color(0xFFB3B3B3);
  static const Color neutral400 = Color(0xFF999999);
  static const Color neutral500 = Color(0xFF737373);
  static const Color neutral600 = Color(0xFF525252);
  static const Color neutral700 = Color(0xFF3D3D3D);
  static const Color neutral800 = Color(0xFF262626);
  static const Color neutral900 = Color(0xFF1A1A1A);
  static const Color white      = Color(0xFFFFFFFF);

  // ══════════════════════════════════════════════════════════════════════════
  // FSSAI Indicators
  // ══════════════════════════════════════════════════════════════════════════
  static const Color vegGreen    = Color(0xFF008000);
  static const Color nonVegBrown = Color(0xFF964B00);

  // ══════════════════════════════════════════════════════════════════════════
  // GLASSMORPHISM
  // ══════════════════════════════════════════════════════════════════════════
  static const Color glassBg       = Color(0x1AFFFFFF); // 10% white
  static const Color glassBorder   = Color(0x33FFFFFF); // 20% white
  static const Color glassHighlight = Color(0x0DFFFFFF); // 5% white
  static const double glassBlur    = 24.0;
  static const double glassBlurLight = 12.0;

  // ══════════════════════════════════════════════════════════════════════════
  // GLOW SHADOWS
  // ══════════════════════════════════════════════════════════════════════════
  static List<BoxShadow> neonGlow({double opacity = 0.3, double blur = 20}) => [
    BoxShadow(color: neon500.withValues(alpha: opacity), blurRadius: blur, spreadRadius: 0),
  ];

  static List<BoxShadow> electricGlow({double opacity = 0.3, double blur = 20}) => [
    BoxShadow(color: electric500.withValues(alpha: opacity), blurRadius: blur, spreadRadius: 0),
  ];

  static List<BoxShadow> saffronGlow({double opacity = 0.25, double blur = 16}) => [
    BoxShadow(color: saffron500.withValues(alpha: opacity), blurRadius: blur, spreadRadius: 0),
  ];

  // ══════════════════════════════════════════════════════════════════════════
  // GRADIENTS
  // ══════════════════════════════════════════════════════════════════════════

  // Primary CTA gradient
  static const LinearGradient neonGradient = LinearGradient(
    colors: [neon400, neon600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // AI / intelligence gradient
  static const LinearGradient electricGradient = LinearGradient(
    colors: [electric400, electric600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Premium glow gradient (green → blue → purple)
  static const LinearGradient premiumGradient = LinearGradient(
    colors: [neon500, electric500, Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Calorie ring gradient
  static const LinearGradient calorieRingGradient = LinearGradient(
    colors: [neon300, neon500, neon600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Macro gradients
  static const LinearGradient proteinGradient = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00C853)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient carbGradient = LinearGradient(
    colors: [Color(0xFF42A5F5), Color(0xFF2979FF)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient fatGradient = LinearGradient(
    colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient fiberGradient = LinearGradient(
    colors: [Color(0xFFB388FF), Color(0xFF7C4DFF)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Heritage accents
  static const LinearGradient saffronGradient = LinearGradient(
    colors: [saffron400, saffron500],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFF1A1510), Color(0xFF0F0D0A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Background mesh gradient (subtle top-left glow)
  static const RadialGradient meshGradient = RadialGradient(
    center: Alignment(-0.8, -0.6),
    radius: 1.2,
    colors: [Color(0xFF0D1F12), Color(0xFF0A0A0F), Color(0xFF050508)],
    stops: [0.0, 0.4, 1.0],
  );

  // Glass card border gradient
  static const LinearGradient glassBorderGradient = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x0DFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Over-target / warning ring
  static const LinearGradient overTargetGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF453A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
