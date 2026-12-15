import 'package:flutter/material.dart';

import 'locale.dart';

// Design tokens taken from the Figma file (dark theme).
class VipColors {
  static const bgBase = Color(0xFF0A1222);
  static const surfaceCard = Color(0xFF13203A);
  static const surfaceHighlight = Color(0xFF162544);
  static const borderDefault = Color(0xFF22314F);
  static const borderSubtle = Color(0xFF1C2B48);
  static const borderStrong = Color(0xFF2A3A5C);
  static const gold = Color(0xFFCDB163);
  static const goldAccent = Color(0xFFE3CF8F);
  static const orange = Color(0xFFE85818);
  static const textPrimary = Color(0xFFF4EEDF);
  static const textSecondary = Color(0xFFB8C0CF);
  static const textTertiary = Color(0xFF9AA3B5);
  static const textMuted = Color(0xFF8F98AB);
  static const success = Color(0xFF8FC46A);
  static const cream = Color(0xFFF4EEDF);
  static const ink = Color(0xFF0A1222);

  static Color goldA(double a) => gold.withValues(alpha: a);
}

ThemeData buildVipTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: VipColors.bgBase,
    colorScheme: const ColorScheme.dark(
      primary: VipColors.gold,
      surface: VipColors.surfaceCard,
      onPrimary: VipColors.ink,
      onSurface: VipColors.textPrimary,
    ),
  );
}

/// Almarai for body text (bundled in assets/fonts, works offline).
TextStyle body({
  double size = 13,
  FontWeight weight = FontWeight.w400,
  Color color = VipColors.textPrimary,
  double? height,
}) => TextStyle(
  fontFamily: 'Almarai',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

/// Display headings: El Messiri in Arabic. In English, Playfair Display, whose
/// Latin is clearer (El Messiri's capital I reads as a lowercase l), with El
/// Messiri kept as the fallback for any Arabic inside the text. Both are
/// bundled variable fonts, weight via the wght axis.
TextStyle display({
  double size = 24,
  FontWeight weight = FontWeight.w700,
  Color color = VipColors.textPrimary,
  double? height,
}) => TextStyle(
  fontFamily: AppLocale.isAr ? 'ElMessiri' : 'PlayfairDisplay',
  fontFamilyFallback: const ['ElMessiri'],
  // Playfair's default old-style digits make "1:00" look like "I:00".
  fontFeatures: AppLocale.isAr ? null : const [FontFeature.liningFigures()],
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
  color: color,
  height: height,
);
