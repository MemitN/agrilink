import 'package:flutter/services.dart';

/// Thin wrapper over Flutter's haptic feedback so call sites read as
/// intent ("confirm", "select") rather than raw feedback types, and so
/// haptics can be globally disabled in one place if ever needed (e.g.
/// a future "reduce motion / haptics" accessibility setting).
class AppHaptics {
  AppHaptics._();

  static bool enabled = true;

  /// Light tap — selecting a tab, toggling a chip, picking a role.
  static void select() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  /// Medium thunk — confirming an action (join cooperative, send message,
  /// submit a form).
  static void confirm() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Sharper buzz — destructive or attention-worthy actions (decline an
  /// inquiry, delete, error states).
  static void warn() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  /// Very light tick — used sparingly for small in-flow feedback like a
  /// successful stamp/verification reveal.
  static void tick() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }
}
