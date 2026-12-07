import 'package:breaking_news/shared/enum/enum.dart';
import 'package:breaking_news/shared/styles/press_theme.dart';
import 'package:flutter/material.dart';

/// Theme map migrated to the Press light and dark themes.
final Map<AppTheme, ThemeData> getThemeData = {
  AppTheme.lightTheme: PressTheme.light,
  AppTheme.darkTheme: PressTheme.dark,
};
