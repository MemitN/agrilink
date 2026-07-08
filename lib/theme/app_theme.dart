import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_spacing.dart';

/// Builds [ThemeData] for the given [brightness]. [AppColors] getters
/// already resolve against the live `appBrightness` notifier, so calling
/// this after that notifier changes produces a theme with the new colors
/// baked in — see [ThemeController] in core/theme_controller.dart for
/// how the rebuild is triggered.
///
/// Fonts: Source Serif 4 (display) + Source Sans 3 (body/UI) — same type
/// superfamily, chosen to read as an official document or land-registry
/// serif rather than an editorial one. See app_type.dart for the full
/// rationale; this file wires the same pairing into Material's own
/// chrome (app bar, buttons, tabs, nav) so nothing falls back to the
/// Material default font.
///
/// Depth: cards and buttons use real soft shadows tinted toward the
/// forest-deep color rather than flat hairline borders + zero elevation
/// — a flat outlined rectangle is the single biggest "feels cheap" tell
/// in a Material app, so this is the one structural fix worth doing
/// globally rather than per-widget.
class AppTheme {
  AppTheme._();

  /// Soft, warm-tinted card shadow — never pure black, always tinted
  /// toward forest-deep so the depth reads as "this app's shadow," not
  /// a generic Material drop shadow.
  static List<BoxShadow> get cardShadow => [
        BoxShadow(color: AppColors.forestDark.withValues(alpha: 0.06), blurRadius: 2, offset: const Offset(0, 1)),
        BoxShadow(color: AppColors.forestDark.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
      ];

  /// Heavier shadow for cards that should feel "lifted" above the rest
  /// of the page — the ledger/loans treatment, modals, sheets.
  static List<BoxShadow> get liftedShadow => [
        BoxShadow(color: AppColors.forestDark.withValues(alpha: 0.10), blurRadius: 4, offset: const Offset(0, 2)),
        BoxShadow(color: AppColors.forestDark.withValues(alpha: 0.16), blurRadius: 28, offset: const Offset(0, 12)),
      ];

  static ThemeData build(Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.parchment,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.forest,
        brightness: brightness,
        primary: AppColors.forest,
        secondary: AppColors.clay,
        surface: AppColors.white,
        error: AppColors.terracotta,
      ),
      textTheme: GoogleFonts.sourceSans3TextTheme(
        brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.forestDark,
        foregroundColor: AppColors.textOnDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.sourceSerif4(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnDark,
        ),
      ),
      // Real elevation instead of a flat outline: a soft shadow plus a
      // hairline that's now closer to a highlight than a border. Actual
      // BoxShadow-based depth (the kind that reads as "lifted paper")
      // happens in the ElevatedCard widget — CardTheme here just makes
      // sure any bare Card() still looks intentional, not bare Material.
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 3,
        shadowColor: AppColors.forestDark.withValues(alpha: 0.18),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.6), width: 0.75),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.cardBorder, width: 0.75),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.cardBorder, width: 0.75),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.forest, width: 1.2),
        ),
        hintStyle: GoogleFonts.sourceSans3(color: AppColors.textHint, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: AppColors.textOnDark,
          elevation: 2,
          shadowColor: AppColors.forestDark.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.sourceSans3(fontSize: 13, fontWeight: FontWeight.w600),
        ).copyWith(
          // A pressed state that actually moves — slightly darker and
          // visibly lower elevation, so tapping reads as tactile rather
          // than just a ripple overlay.
          elevation: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return 0;
            return 2;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return AppColors.forestDark;
            return AppColors.forest;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,
          side: BorderSide(color: AppColors.forest, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.sourceSans3(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 0.75,
        space: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.clay,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.sourceSans3(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.sourceSans3(fontSize: 13, fontWeight: FontWeight.w400),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        elevation: 8,
        shadowColor: AppColors.forestDark.withValues(alpha: 0.12),
        indicatorColor: AppColors.clay.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.sourceSans3(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.forest : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? AppColors.forest : AppColors.textSecondary);
        }),
      ),
    );
  }

  /// Retained for any code that still calls `AppTheme.light()` directly —
  /// equivalent to `build(Brightness.light)`.
  static ThemeData light() => build(Brightness.light);
}
