import 'package:flutter/material.dart';

/// Global brightness flag that [AppColors] reads from. Driven by
/// [ThemeController] (see app_theme.dart) whenever the person toggles
/// dark mode in Settings. Kept as a plain ValueNotifier rather than
/// threading a palette through every widget's constructor — that would
/// touch every screen file; this keeps the existing `AppColors.forest`
/// call sites working everywhere while still being a real, live toggle.
final ValueNotifier<Brightness> appBrightness = ValueNotifier(Brightness.light);

/// Agrilink color palette. Each getter resolves against the current
/// [appBrightness] so flipping dark mode actually repaints every screen
/// that reads `AppColors.x`, without requiring BuildContext at the call
/// site.
///
/// Grounded in the visual language of a cooperative passbook rather than
/// a generic agri-tech dashboard: deep forest for chrome and trust,
/// sun-baked clay as the single accent, warm parchment instead of stark
/// white for surfaces (light mode); a warm charcoal rather than pure
/// black in dark mode, so the "ledger" feel survives.
class AppColors {
  AppColors._();

  static bool get _isDark => appBrightness.value == Brightness.dark;

  // Core brand
  static Color get forest => _isDark ? const Color(0xFF4A9B73) : const Color(0xFF1B4332);
  static Color get forestDark => _isDark ? const Color(0xFF0A1A12) : const Color(0xFF0F2818);
  static Color get leaf => _isDark ? const Color(0xFF6FA84A) : const Color(0xFF2D5016);
  static Color get clay => _isDark ? const Color(0xFFE0B888) : const Color(0xFFD4A574);
  static Color get clayDeep => _isDark ? const Color(0xFFD4A574) : const Color(0xFF9C7A2E);
  static Color get terracotta => _isDark ? const Color(0xFFE0695A) : const Color(0xFFC44536);

  // Surfaces
  static Color get parchment => _isDark ? const Color(0xFF121814) : const Color(0xFFFBF8F1);
  static Color get parchmentDeep => _isDark ? const Color(0xFF242F28) : const Color(0xFFF4EFE3);
  static Color get cardBorder => _isDark ? const Color(0xFF36433A) : const Color(0xFFE3DCC8);
  static Color get white => _isDark ? const Color(0xFF1C2620) : const Color(0xFFFFFFFF);

  // Text
  static Color get textPrimary => _isDark ? const Color(0xFFEDE8DC) : const Color(0xFF0F2818);
  static Color get textSecondary => _isDark ? const Color(0xFFAFA694) : const Color(0xFF5C5546);
  static Color get textHint => _isDark ? const Color(0xFF7A7264) : const Color(0xFF9C9484);
  static Color get textOnDark => const Color(0xFFEDE8DC); // header chrome stays dark in both modes
  static Color get textOnDarkMuted => const Color(0xB3EDE8DC);

  // Status
  static Color get verifiedBg => _isDark ? const Color(0xFF1E3318) : const Color(0xFFEDF2E3);
  static Color get verifiedText => _isDark ? const Color(0xFF8FCB6A) : const Color(0xFF27500A);
  static Color get pendingBg => _isDark ? const Color(0xFF3A2E14) : const Color(0xFFFAF1DC);
  static Color get pendingText => _isDark ? const Color(0xFFE0C078) : const Color(0xFF5C4A1E);
  static Color get alertText => terracotta;
}
