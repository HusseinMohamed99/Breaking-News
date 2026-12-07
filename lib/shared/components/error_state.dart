import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Arabic error state styled in Dlwaqti tokens with a teal pill retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title = 'حدث خطأ أثناء تحميل الأخبار.',
    this.details,
    this.onRetry,
    this.retryLabel = 'إعادة المحاولة',
  });

  final String title;
  final String? details;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final detailText = details?.trim();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: 1.5),
            boxShadow: palette.softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: palette.breakingRed.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 30,
                  color: palette.breakingRed,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
              ),
              if (detailText != null && detailText.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  detailText,
                  textAlign: TextAlign.center,
                  style: DlwaqtiTextStyles.meta(color: palette.muted),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: onRetry,
                  child: Text(retryLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
