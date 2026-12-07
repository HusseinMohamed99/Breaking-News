import 'package:breaking_news/shared/enum/enum.dart';
import 'package:breaking_news/shared/styles/dlwaqti_theme.dart';
import 'package:flutter/material.dart';

/// Theme map delegated to the Dlwaqti light and dark themes.
final Map<AppTheme, ThemeData> getThemeData = {
  AppTheme.lightTheme: DlwaqtiTheme.light,
  AppTheme.darkTheme: DlwaqtiTheme.dark,
};
