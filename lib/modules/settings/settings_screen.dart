import 'package:breaking_news/core/preferences/app_theme_preference.dart';
import 'package:breaking_news/core/utils/article_sorting.dart';
import 'package:breaking_news/modules/notifications/notifications_screen.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/services/remote_config_service.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

/// Public landing page shared when the user shares the app itself.
const String dlwaqtiLandingUrl =
    'https://husseinmohamed99.github.io/Akhbar-Dlwaqti/';

/// Settings + about: appearance, article font size, notifications entry,
/// local-data controls, sharing the app, and an honest about section.
///
/// Everything here is local to the device: the app has no account and
/// collects no personal data, and the copy below says exactly that.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
    if (confirmed == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return BlocBuilder<NewsCubit, NewsStates>(
      builder: (context, state) {
        final cubit = NewsCubit.get(context);

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              children: [
                Text(
                  'الإعدادات',
                  style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  'ظبّط التطبيق على مزاجك، كل حاجة بتتحفظ على جهازك بس.',
                  style: DlwaqtiTextStyles.label(color: palette.muted),
                ),
                const SizedBox(height: 20),
                _SettingsCard(
                  title: 'المظهر',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final preference in AppThemePreference.values)
                        _ChoicePill(
                          label: preference.label,
                          isSelected: cubit.themePreference == preference,
                          onTap: () => cubit.setThemePreference(preference),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsCard(
                  title: 'حجم خط المقال',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final step in ArticleFontScale.steps)
                        _ChoicePill(
                          label: switch (step) {
                            0.9 => 'صغير',
                            1.0 => 'عادي',
                            1.15 => 'كبير',
                            _ => 'كبير أوي',
                          },
                          isSelected: cubit.articleFontScale == step,
                          onTap: () => cubit.setArticleFontScale(step),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsCard(
                  title: 'الإشعارات',
                  child: _SettingsTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'تنبيهات الأخبار الجديدة',
                    subtitle: cubit.unreadNotificationCount > 0
                        ? 'عندك ${cubit.unreadNotificationCount} تنبيه لسه ما اتقراش'
                        : 'عاجل ورياضة وصحة، على جهازك بس',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsCard(
                  title: 'بياناتك على الجهاز',
                  child: Column(
                    children: [
                      _SettingsTile(
                        icon: Icons.ios_share_rounded,
                        title: 'تصدير المحفوظات',
                        subtitle: cubit.savedArticles.isEmpty
                            ? 'احفظ مقالات الأول وبعدين صدّرها'
                            : 'ابعت قائمة محفوظاتك لأي مكان كنسخة احتياطية',
                        onTap: cubit.savedArticles.isEmpty
                            ? null
                            : () {
                                SharePlus.instance.share(
                                  ShareParams(
                                    text: cubit.buildSavedExportText(),
                                  ),
                                );
                              },
                      ),
                      const SizedBox(height: 6),
                      _SettingsTile(
                        icon: Icons.history_rounded,
                        title: 'مسح سجل القراءة',
                        subtitle:
                            '${cubit.readingHistory.length} مقال في «قرأتها قبل كده»',
                        onTap: cubit.readingHistory.isEmpty
                            ? null
                            : () => _confirm(
                                  context,
                                  title: 'مسح سجل القراءة؟',
                                  message:
                                      'هيتمسح سجل المقالات اللي فتحتها من على جهازك.',
                                  onConfirm: cubit.clearReadingHistory,
                                ),
                      ),
                      const SizedBox(height: 6),
                      _SettingsTile(
                        icon: Icons.bookmark_border_rounded,
                        title: 'مسح المحفوظات',
                        subtitle:
                            '${cubit.savedArticles.length} مقال محفوظ عندك',
                        onTap: cubit.savedArticles.isEmpty
                            ? null
                            : () => _confirm(
                                  context,
                                  title: 'مسح المحفوظات؟',
                                  message:
                                      'هيتمسح كل المقالات المحفوظة من على جهازك ومش هترجع.',
                                  onConfirm: cubit.clearSavedArticles,
                                ),
                      ),
                      const SizedBox(height: 6),
                      _SettingsTile(
                        icon: Icons.search_off_rounded,
                        title: 'مسح آخر عمليات البحث',
                        subtitle:
                            '${cubit.recentSearches.length} عملية بحث محفوظة',
                        onTap: cubit.recentSearches.isEmpty
                            ? null
                            : () => _confirm(
                                  context,
                                  title: 'مسح آخر عمليات البحث؟',
                                  message:
                                      'هيتمسح سجل البحث المحفوظ على جهازك.',
                                  onConfirm: cubit.clearRecentSearches,
                                ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsCard(
                  title: 'عن أخبار دلوقتي',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'تطبيق أخبار عربي بيبدأ بمصر أولاً، وبعدها العالم '
                        'العربي والعالم. من غير حساب، ومن غير إعلانات، '
                        'ومش بيجمع أي بيانات شخصية عنك: محفوظاتك وبحثك '
                        'وسجل قراءتك على جهازك وبس.',
                        style: DlwaqtiTextStyles.body(color: palette.ink),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'أخبار مصر بنجمّعها بالبحث بالكلمات المفتاحية من '
                        'مصادر عربية، وقسم العالم بالإنجليزية من مصادر '
                        'عالمية. النص الكامل لأي مقال دايمًا عند المصدر '
                        'الأصلي.',
                        style: DlwaqtiTextStyles.body(color: palette.muted),
                      ),
                      const SizedBox(height: 14),
                      _SettingsTile(
                        icon: Icons.share_outlined,
                        title: 'شارك التطبيق',
                        subtitle: 'ابعت لينك «أخبار دلوقتي» لصحابك',
                        onTap: () {
                          SharePlus.instance.share(
                            ShareParams(
                              text: 'أخبار دلوقتي — أخبار مصر والعرب '
                                  'والعالم في تطبيق واحد سريع ومن غير '
                                  'إعلانات:\n$dlwaqtiLandingUrl',
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'الإصدار $currentAppVersion',
                        textAlign: TextAlign.center,
                        style: DlwaqtiTextStyles.meta(color: palette.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? palette.primary : palette.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? palette.primary : palette.border,
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: DlwaqtiTextStyles.boldLabel(
              color: isSelected ? palette.onPrimary : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final enabled = onTap != null;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 21, color: palette.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: DlwaqtiTextStyles.boldLabel(color: palette.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: DlwaqtiTextStyles.meta(color: palette.muted),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: palette.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
