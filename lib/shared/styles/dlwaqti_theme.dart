import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Builds light and dark [ThemeData] for the "Dlwaqti" (دلوقتي) design system.
class DlwaqtiTheme {
  const DlwaqtiTheme._();

  static final ThemeData light = _buildTheme(
    brightness: Brightness.light,
    palette: DlwaqtiColors.light,
  );

  static final ThemeData dark = _buildTheme(
    brightness: Brightness.dark,
    palette: DlwaqtiColors.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required DlwaqtiPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.amber,
      onSecondary: DlwaqtiColors.lightInk,
      error: palette.breakingRed,
      onError: DlwaqtiColors.onPrimary,
      surface: palette.card,
      onSurface: palette.ink,
      outline: palette.border,
      surfaceContainerHighest: palette.surfaceMuted,
    );

    final textTheme = TextTheme(
      displaySmall: DlwaqtiTextStyles.articleDetailTitle(color: palette.ink),
      headlineMedium: DlwaqtiTextStyles.wordmark(color: palette.ink),
      headlineSmall: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
      titleLarge: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
      titleMedium: DlwaqtiTextStyles.cardTitle(color: palette.ink),
      titleSmall: DlwaqtiTextStyles.label(color: palette.muted),
      bodyLarge: DlwaqtiTextStyles.articleBody(color: palette.ink),
      bodyMedium: DlwaqtiTextStyles.body(color: palette.ink),
      bodySmall: DlwaqtiTextStyles.meta(color: palette.muted),
      labelLarge: DlwaqtiTextStyles.boldLabel(color: palette.ink),
      labelMedium: DlwaqtiTextStyles.meta(color: palette.muted),
      labelSmall: DlwaqtiTextStyles.meta(color: palette.muted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: DlwaqtiTextStyles.fontFamily,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.card,
      dividerColor: Colors.transparent,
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
        titleTextStyle: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
        iconTheme: IconThemeData(color: palette.ink),
        actionsIconTheme: IconThemeData(color: palette.ink),
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: palette.border, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: DlwaqtiTextStyles.boldLabel(color: palette.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: DlwaqtiTextStyles.boldLabel(color: palette.ink),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        hintStyle: DlwaqtiTextStyles.body(color: palette.muted),
        labelStyle: DlwaqtiTextStyles.body(color: palette.muted),
        prefixIconColor: palette.muted,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: palette.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: palette.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: palette.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: palette.breakingRed, width: 1.5),
        ),
      ),
      textTheme: textTheme,
    );
  }
}
