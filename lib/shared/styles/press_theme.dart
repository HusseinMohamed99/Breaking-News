import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Builds the light and dark "Press" [ThemeData] definitions.
class PressTheme {
  const PressTheme._();

  static final ThemeData light = _buildTheme(
    brightness: Brightness.light,
    palette: PressColors.light,
  );

  static final ThemeData dark = _buildTheme(
    brightness: Brightness.dark,
    palette: PressColors.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required PressPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.accent,
      onSecondary: palette.onAccent,
      error: palette.accent,
      onError: palette.onAccent,
      surface: palette.surface,
      onSurface: palette.ink,
      outline: palette.rule,
      surfaceContainerHighest: palette.surfaceMuted,
    );

    final textTheme = TextTheme(
      displaySmall: PressTextStyles.displayHeadline(color: palette.ink),
      headlineMedium: PressTextStyles.headline(color: palette.ink),
      headlineSmall: PressTextStyles.headline(color: palette.ink),
      titleLarge: PressTextStyles.headline(color: palette.ink),
      titleMedium: PressTextStyles.title(color: palette.ink),
      titleSmall: PressTextStyles.label(color: palette.inkSecondary),
      bodyLarge: PressTextStyles.body(color: palette.ink),
      bodyMedium: PressTextStyles.body(color: palette.ink),
      bodySmall: PressTextStyles.meta(color: palette.inkSecondary),
      labelLarge: PressTextStyles.label(color: palette.ink),
      labelMedium: PressTextStyles.meta(color: palette.inkSecondary),
      labelSmall: PressTextStyles.meta(color: palette.inkSecondary),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: PressTextStyles.bodyFontFamily,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.surface,
      dividerColor: palette.rule,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 16,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: palette.background,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          statusBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
        titleTextStyle: PressTextStyles.headline(color: palette.ink),
        iconTheme: IconThemeData(color: palette.ink),
        actionsIconTheme: IconThemeData(color: palette.ink),
        shape: Border(
          bottom: BorderSide(color: palette.rule, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.rule, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.rule,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: palette.surface,
        selectedItemColor: palette.accent,
        unselectedItemColor: palette.inkSecondary,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedIconTheme: IconThemeData(size: 24, color: palette.accent),
        unselectedIconTheme:
            IconThemeData(size: 22, color: palette.inkSecondary),
        selectedLabelStyle: PressTextStyles.meta(color: palette.accent),
        unselectedLabelStyle:
            PressTextStyles.meta(color: palette.inkSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: PressTextStyles.label(color: palette.onAccent),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: PressTextStyles.body(color: palette.inkSecondary),
        labelStyle: PressTextStyles.body(color: palette.inkSecondary),
        prefixIconColor: palette.inkSecondary,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.rule),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.rule),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.accent),
        ),
      ),
      textTheme: textTheme,
    );
  }
}
