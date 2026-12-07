import 'package:flutter/material.dart';

/// Editorial "Press" typography scale tuned for Arabic script.
///
/// Headlines use bundled **Amiri** (Bold), while titles, body, captions, and
/// metadata use bundled **Cairo** with explicit `wght` font variations so the
/// variable TTF renders crisp Regular (400), Medium (500), and Bold (700)
/// weights across platforms. Line heights leave room for Arabic ascenders and
/// diacritics.
class PressTextStyles {
  const PressTextStyles._();

  static const String headlineFontFamily = 'Amiri';
  static const String bodyFontFamily = 'Cairo';

  static const List<FontVariation> _regularWeight = [
    FontVariation('wght', 400),
  ];
  static const List<FontVariation> _mediumWeight = [
    FontVariation('wght', 500),
  ];
  static const List<FontVariation> _boldWeight = [
    FontVariation('wght', 700),
  ];

  static TextStyle displayHeadline({Color? color}) => TextStyle(
        fontFamily: headlineFontFamily,
        fontSize: 26,
        height: 1.38,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle headline({Color? color}) => TextStyle(
        fontFamily: headlineFontFamily,
        fontSize: 22,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle title({Color? color}) => TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w700,
        fontVariations: _boldWeight,
        color: color,
      );

  static TextStyle body({Color? color}) => TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        height: 1.55,
        fontWeight: FontWeight.w400,
        fontVariations: _regularWeight,
        color: color,
      );

  static TextStyle label({Color? color}) => TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w500,
        fontVariations: _mediumWeight,
        color: color,
      );

  static TextStyle caption({Color? color}) => TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 13,
        height: 1.45,
        fontWeight: FontWeight.w400,
        fontVariations: _regularWeight,
        color: color,
      );

  static TextStyle meta({Color? color}) => TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w500,
        fontVariations: _mediumWeight,
        color: color,
      );
}
