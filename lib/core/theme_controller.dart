import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Drives the app's light/dark mode. Setting [brightness] updates the
/// global [appBrightness] notifier (which every `AppColors.x` getter
/// reads from) and notifies listeners so [MaterialApp.theme] rebuilds
/// with [AppTheme.build] using the new colors.
///
/// Persistence is intentionally left as a TODO: wrap `setBrightness` to
/// also write to `shared_preferences` (or wherever your app keeps user
/// settings) once a backend/local-storage layer exists. For now the
/// preference lives only in memory for the session.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  Brightness resolvedBrightness(BuildContext context) {
    if (_mode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context);
    }
    return _mode == ThemeMode.dark ? Brightness.dark : Brightness.light;
  }

  void setMode(ThemeMode mode, BuildContext context) {
    _mode = mode;
    final resolved = resolvedBrightness(context);
    appBrightness.value = resolved;
    notifyListeners();
  }

  void syncWithSystem(BuildContext context) {
    if (_mode == ThemeMode.system) {
      appBrightness.value = MediaQuery.platformBrightnessOf(context);
    }
  }
}
