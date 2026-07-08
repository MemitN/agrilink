import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Type roles for Agrilink.
///
/// - Display: Source Serif 4 — used for listing titles, the wordmark,
///   and section anchors. Reads as an official document or land-registry
///   serif rather than an editorial one, which is the right register for
///   a platform handling land, loans, and verification.
/// - Body / UI: Source Sans 3 — same type family as the display face
///   (both from the Source Serif/Sans superfamily), so the pairing reads
///   as deliberately chosen rather than a display font bolted onto a
///   generic UI stack. Legible at small sizes on low-end screens.
/// - Data: JetBrains Mono — prices, GPS coordinates, loan figures read
///   like entries in a record, not decorative text.
///
/// Colors default to null and are resolved inside each method (not as
/// a default parameter value) because AppColors.* are getters that
/// respond to the live dark-mode toggle, not compile-time constants —
/// default parameter values must be const, so resolution happens here.
class AppType {
  AppType._();

  static TextStyle display({
    double size = 18,
    Color? color,
    FontWeight weight = FontWeight.w600,
  }) {
    return GoogleFonts.sourceSerif4(
      fontSize: size,
      color: color ?? AppColors.textPrimary,
      fontWeight: weight,
      letterSpacing: 0.1,
    );
  }

  static TextStyle body({
    double size = 14,
    Color? color,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.sourceSans3(
      fontSize: size,
      color: color ?? AppColors.textPrimary,
      fontWeight: weight,
      height: 1.4,
    );
  }

  static TextStyle label({
    double size = 11,
    Color? color,
    double letterSpacing = 0.6,
  }) {
    return GoogleFonts.sourceSans3(
      fontSize: size,
      color: color ?? AppColors.textHint,
      fontWeight: FontWeight.w600,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle data({
    double size = 14,
    Color? color,
    FontWeight weight = FontWeight.w500,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      color: color ?? AppColors.textPrimary,
      fontWeight: weight,
    );
  }
}
