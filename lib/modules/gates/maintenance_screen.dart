import 'package:breaking_news/modules/gates/gate_notice_scaffold.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:flutter/material.dart';

/// Arabic maintenance gate screen shown when Remote Config enables maintenance.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({
    super.key,
    required this.onRetry,
    this.isChecking = false,
  });

  final Future<void> Function() onRetry;
  final bool isChecking;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    return GateNoticeScaffold(
      icon: Icons.build_circle_outlined,
      accentColor: palette.amber,
      badgeLabel: 'صيانة مجدولة',
      title: 'التطبيق قيد الصيانة حالياً',
      description:
          'نعمل على تحسين الخدمة لتجربة أسرع وأفضل. يرجى المحاولة مرة أخرى بعد قليل.',
      actionLabel: 'إعادة المحاولة',
      onAction: onRetry,
      isChecking: isChecking,
    );
  }
}
