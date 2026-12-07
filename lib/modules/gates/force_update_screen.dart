import 'package:breaking_news/modules/gates/gate_notice_scaffold.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:flutter/material.dart';

/// Arabic force-update gate screen shown when app version < min_supported_version.
class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({
    super.key,
    required this.currentVersion,
    required this.minSupportedVersion,
    required this.onRecheck,
    this.isChecking = false,
  });

  final String currentVersion;
  final String minSupportedVersion;
  final Future<void> Function() onRecheck;
  final bool isChecking;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    return GateNoticeScaffold(
      icon: Icons.system_update_rounded,
      accentColor: palette.primary,
      badgeLabel: 'تحديث مطلوب',
      title: 'يتوفر إصدار جديد من التطبيق',
      description:
          'يرجى تحديث أخبار دلوقتي إلى أحدث إصدار لمتابعة القراءة بأفضل أداء واستقرار.',
      footerText:
          'الإصدار الحالي: $currentVersion  •  الحد الأدنى المطلوب: $minSupportedVersion',
      actionLabel: 'إعادة التحقق',
      onAction: onRecheck,
      isChecking: isChecking,
    );
  }
}
