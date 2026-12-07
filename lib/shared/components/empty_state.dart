import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';

/// Arabic editorial empty state for feeds or searches with no articles.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.message = 'لا توجد أخبار حالياً.',
    this.icon = Icons.article_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: palette.inkSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: PressTextStyles.body(color: palette.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
