import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:flutter/material.dart';

/// Legacy color aliases migrated to the Press palette tokens.
class AppColorsDark {
  static const Color primaryDarkColor = PressColors.darkBackground;
  static const Color textColor = PressColors.darkInk;
}

class AppColorsLight {
  static const Color primaryColor = PressColors.lightPaper;
  static const Color blackColor = PressColors.lightInk;
  static const Color secondaryColor = PressColors.lightBreakingRed;
}

class AppMainColors {
  static const Color greenColor = Color(0xff4CAF50);
  static const Color redColor = PressColors.lightBreakingRed;
  static const Color greyColor = PressColors.lightInkSecondary;
  static const Color blueColor = PressColors.darkAccent;
  static const Color dividerColor = PressColors.lightRule;
  static const Color whiteColor = PressColors.lightSurface;
}
