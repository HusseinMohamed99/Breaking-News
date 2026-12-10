import 'package:flutter/material.dart';

/// How the user wants the app appearance chosen.
///
/// Stored as its [name] so older installs keep working if the set of
/// options ever changes. [system] follows the device setting, which is
/// the default for new installs.
enum AppThemePreference {
  system('حسب الجهاز'),
  light('فاتح'),
  dark('غامق');

  const AppThemePreference(this.label);

  /// Arabic label shown in settings.
  final String label;

  /// The Material [ThemeMode] this preference resolves to.
  ThemeMode get themeMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  /// Parses a stored value defensively: anything unknown (including
  /// `null` from a fresh install) falls back to [system], unless a
  /// legacy `isDark` boolean from an older install says otherwise.
  static AppThemePreference decode(String? stored, {bool? legacyIsDark}) {
    for (final preference in AppThemePreference.values) {
      if (preference.name == stored) return preference;
    }
    if (legacyIsDark != null) {
      return legacyIsDark ? AppThemePreference.dark : AppThemePreference.light;
    }
    return AppThemePreference.system;
  }
}
