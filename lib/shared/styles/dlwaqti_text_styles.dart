import 'package:flutter/material.dart';

/// "Dlwaqti" (دلوقتي) typography scale built exclusively on bundled **Cairo**.
///
/// Headlines use Cairo ExtraBold/Black (`w800`/`w900`), while body and
/// metadata use Cairo `w400`/`w600` with explicit `wght` font variations.
class DlwaqtiTextStyles {
  const DlwaqtiTextStyles._();

  static const String fontFamily = 'Cairo';

  static const List<FontVariation> _regularWeight = [
    FontVariation('wght', 400),
  ];
  static const List<FontVariation> _semiBoldWeight = [
    FontVariation('wght', 600),
  ];
  static const List<FontVariation> _extraBoldWeight = [
    FontVariation('wght', 800),
  ];
  static const List<FontVariation> _blackWeight = [
    FontVariation('wght', 900),
  ];

  static TextStyle wordmark({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 25,
        height: 1.25,
        fontWeight: FontWeight.w900,
        fontVariations: _blackWeight,
        color: color,
      );

  static TextStyle articleDetailTitle({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 27,
        height: 1.4,
        fontWeight: FontWeight.w900,
        fontVariations: _blackWeight,
        color: color,
      );

  static TextStyle heroHeadline({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 25,
        height: 1.38,
        fontWeight: FontWeight.w900,
        fontVariations: _blackWeight,
        color: color,
      );

  static TextStyle sectionTitle({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 19,
        height: 1.35,
        fontWeight: FontWeight.w800,
        fontVariations: _extraBoldWeight,
        color: color,
      );

  static TextStyle cardTitle({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.5,
        height: 1.42,
        fontWeight: FontWeight.w900,
        fontVariations: _blackWeight,
        color: color,
      );

  static TextStyle railTitle({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w900,
        fontVariations: _blackWeight,
        color: color,
      );

  static TextStyle body({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        height: 1.65,
        fontWeight: FontWeight.w400,
        fontVariations: _regularWeight,
        color: color,
      );

  static TextStyle articleBody({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.5,
        height: 2.0,
        fontWeight: FontWeight.w400,
        fontVariations: _regularWeight,
        color: color,
      );

  static TextStyle label({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        height: 1.35,
        fontWeight: FontWeight.w600,
        fontVariations: _semiBoldWeight,
        color: color,
      );

  static TextStyle boldLabel({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        height: 1.35,
        fontWeight: FontWeight.w800,
        fontVariations: _extraBoldWeight,
        color: color,
      );

  static TextStyle meta({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w600,
        fontVariations: _semiBoldWeight,
        color: color,
      );
}
