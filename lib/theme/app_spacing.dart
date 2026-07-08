/// Spacing and corner-radius tokens, kept as plain doubles so they can be
/// used in EdgeInsets, SizedBox, and BorderRadius without ceremony.
class AppSpace {
  AppSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  AppRadius._();

  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double pill = 999;
}
