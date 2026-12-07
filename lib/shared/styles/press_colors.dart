import 'package:flutter/material.dart';

/// Editorial "Press" color tokens for light (warm paper) and dark modes.
class PressColors {
  const PressColors._();

  // Light palette — warm newsprint paper + deep ink + breaking red.
  static const Color lightPaper = Color(0xFFFAF8F3);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF0ECE1);
  static const Color lightInk = Color(0xFF16130E);
  static const Color lightInkSecondary = Color(0xFF5D574D);
  static const Color lightRule = Color(0xFFE2DDD0);
  static const Color lightBreakingRed = Color(0xFFC8102E);

  // Dark palette — charcoal slate + off-white ink + warm red accent.
  static const Color darkBackground = Color(0xFF101014);
  static const Color darkSurface = Color(0xFF1A1A20);
  static const Color darkSurfaceMuted = Color(0xFF25252E);
  static const Color darkInk = Color(0xFFF2EFE9);
  static const Color darkInkSecondary = Color(0xFFA7A299);
  static const Color darkRule = Color(0xFF2D2D36);
  static const Color darkAccent = Color(0xFFE5484D);

  static const Color onAccent = Color(0xFFFFFFFF);

  static const PressPalette light = PressPalette(
    background: lightPaper,
    surface: lightSurface,
    surfaceMuted: lightSurfaceMuted,
    ink: lightInk,
    inkSecondary: lightInkSecondary,
    rule: lightRule,
    accent: lightBreakingRed,
    onAccent: onAccent,
  );

  static const PressPalette dark = PressPalette(
    background: darkBackground,
    surface: darkSurface,
    surfaceMuted: darkSurfaceMuted,
    ink: darkInk,
    inkSecondary: darkInkSecondary,
    rule: darkRule,
    accent: darkAccent,
    onAccent: onAccent,
  );

  /// Resolves the active [PressPalette] from the current [Theme] brightness.
  static PressPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// Resolved semantic color palette for the active theme brightness.
class PressPalette {
  const PressPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkSecondary,
    required this.rule,
    required this.accent,
    required this.onAccent,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkSecondary;
  final Color rule;
  final Color accent;
  final Color onAccent;
}
