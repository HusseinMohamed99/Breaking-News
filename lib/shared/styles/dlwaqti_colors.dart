import 'package:flutter/material.dart';

/// "Dlwaqti" (دلوقتي) design system color palettes for light and dark themes.
class DlwaqtiColors {
  const DlwaqtiColors._();

  // Light palette
  static const Color lightBackground = Color(0xFFF7F5F0);
  static const Color lightInk = Color(0xFF14201B);
  static const Color lightMuted = Color(0xFF7C8A82);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE8E4D8);
  static const Color lightPrimary = Color(0xFF0B6B4F);
  static const Color lightSurfaceMuted = Color(0xFFECE8DC);

  // Dark palette
  static const Color darkBackground = Color(0xFF0C1210);
  static const Color darkInk = Color(0xFFEDF3EF);
  static const Color darkMuted = Color(0xFF8FA39A);
  static const Color darkCard = Color(0xFF16201C);
  static const Color darkBorder = Color(0xFF22302A);
  static const Color darkPrimary = Color(0xFF2FBF8F);
  static const Color darkSurfaceMuted = Color(0xFF1E2B26);

  // Shared accents
  static const Color amber = Color(0xFFF2A93B);
  static const Color breakingRed = Color(0xFFE5484D);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color floatingBar = Color(0xFF14201B);

  /// Deterministic editorial palette for 21px source-initial avatars.
  static const List<Color> sourceAvatarPalette = [
    Color(0xFF0B6B4F),
    Color(0xFF1D4E89),
    Color(0xFFB35C1E),
    Color(0xFF6B3FA0),
    Color(0xFF9E2A2B),
    Color(0xFF2B6E7D),
  ];

  static Color sourceAvatarColor(String sourceName) {
    final normalized = sourceName.trim();
    if (normalized.isEmpty) return lightPrimary;
    var hash = 0;
    for (final unit in normalized.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return sourceAvatarPalette[hash % sourceAvatarPalette.length];
  }

  static const DlwaqtiPalette light = DlwaqtiPalette(
    brightness: Brightness.light,
    background: lightBackground,
    ink: lightInk,
    muted: lightMuted,
    card: lightCard,
    border: lightBorder,
    primary: lightPrimary,
    amber: amber,
    breakingRed: breakingRed,
    surfaceMuted: lightSurfaceMuted,
    onPrimary: onPrimary,
    floatingBar: floatingBar,
    shadowColor: Color(0x1214201B),
  );

  static const DlwaqtiPalette dark = DlwaqtiPalette(
    brightness: Brightness.dark,
    background: darkBackground,
    ink: darkInk,
    muted: darkMuted,
    card: darkCard,
    border: darkBorder,
    primary: darkPrimary,
    amber: amber,
    breakingRed: breakingRed,
    surfaceMuted: darkSurfaceMuted,
    onPrimary: Color(0xFF071A13),
    floatingBar: Color(0xFF16201C),
    shadowColor: Color(0x33000000),
  );

  /// Resolves the active [DlwaqtiPalette] from the current [Theme] brightness.
  static DlwaqtiPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// Resolved semantic colors for the active brightness.
class DlwaqtiPalette {
  const DlwaqtiPalette({
    required this.brightness,
    required this.background,
    required this.ink,
    required this.muted,
    required this.card,
    required this.border,
    required this.primary,
    required this.amber,
    required this.breakingRed,
    required this.surfaceMuted,
    required this.onPrimary,
    required this.floatingBar,
    required this.shadowColor,
  });

  final Brightness brightness;
  final Color background;
  final Color ink;
  final Color muted;
  final Color card;
  final Color border;
  final Color primary;
  final Color amber;
  final Color breakingRed;
  final Color surfaceMuted;
  final Color onPrimary;
  final Color floatingBar;
  final Color shadowColor;

  List<BoxShadow> get softShadow => brightness == Brightness.light
      ? [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ]
      : const <BoxShadow>[];
}
