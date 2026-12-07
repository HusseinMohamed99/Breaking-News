import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Shared Dlwaqti-styled Arabic RTL gate screen layout for blocking notices.
class GateNoticeScaffold extends StatelessWidget {
  const GateNoticeScaffold({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.badgeLabel,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.isChecking = false,
    this.checkingLabel = 'جاري التحقق...',
    this.footerText,
  });

  final IconData icon;
  final Color accentColor;
  final String badgeLabel;
  final String title;
  final String description;
  final String actionLabel;
  final Future<void> Function() onAction;
  final bool isChecking;
  final String checkingLabel;
  final String? footerText;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'أخبار ',
                          style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                        ),
                        TextSpan(
                          text: 'دلوقتي',
                          style: DlwaqtiTextStyles.wordmark(
                            color: palette.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: palette.border, width: 1.5),
                  boxShadow: palette.softShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 34,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeLabel,
                        style: DlwaqtiTextStyles.boldLabel(color: accentColor),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: DlwaqtiTextStyles.body(color: palette.muted),
                    ),
                    if (footerText != null &&
                        footerText!.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          footerText!,
                          textAlign: TextAlign.center,
                          style: DlwaqtiTextStyles.meta(color: palette.ink),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isChecking ? null : () => onAction(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isChecking) ...[
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: palette.onPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(isChecking ? checkingLabel : actionLabel),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
