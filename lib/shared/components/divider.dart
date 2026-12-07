import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:flutter/material.dart';

/// Subtle horizontal editorial hairline rule.
class MyDivider extends StatelessWidget {
  const MyDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        width: double.infinity,
        height: 1,
        color: palette.rule,
      ),
    );
  }
}
