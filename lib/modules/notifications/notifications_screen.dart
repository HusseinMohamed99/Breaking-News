import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/components/empty_state.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Notifications inbox + settings.
///
/// Honest scope, stated in the UI: notifications are generated on-device
/// when the app detects a genuinely new headline on open/refresh. There
/// is no backend, so nothing arrives as server push in the background.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NewsCubit.get(context).markAllNotificationsRead();
    });
  }

  Future<void> _toggleCategory(
    NewsCubit cubit,
    NotificationCategory category,
    bool enabled,
  ) async {
    final granted = await cubit.setNotificationCategory(category, enabled);
    if (!mounted || !enabled || granted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'الإشعارات مقفولة من إعدادات الجهاز. '
          'فعّلها من إعدادات التطبيق عشان توصلك التنبيهات.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<NewsCubit, NewsStates>(
          builder: (context, _) {
            final cubit = NewsCubit.get(context);
            final inbox = cubit.notificationInbox;

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
              children: [
                Row(
                  children: [
                    Material(
                      color: palette.card,
                      shape: CircleBorder(
                        side: BorderSide(color: palette.border, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Padding(
                          padding: const EdgeInsets.all(9),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: palette.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'الإشعارات',
                      style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _SettingsCard(
                  preferences: cubit.notificationPreferences,
                  onToggle: (category, enabled) =>
                      _toggleCategory(cubit, category, enabled),
                  onToggleQuietHours: cubit.setQuietHours,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: palette.amber.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: palette.amber,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'التنبيه بيوصلك لما التطبيق يلاقي خبر جديد وانت '
                          'فاتحه أو عند التحديث. مفيش إشعارات بتوصل من '
                          'سيرفر والتطبيق مقفول.',
                          style: DlwaqtiTextStyles.label(color: palette.ink),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'آخر التنبيهات',
                      style: DlwaqtiTextStyles.sectionTitle(
                        color: palette.ink,
                      ),
                    ),
                    if (inbox.isNotEmpty)
                      TextButton(
                        onPressed: cubit.clearNotificationInbox,
                        child: Text(
                          'مسح الكل',
                          style: DlwaqtiTextStyles.boldLabel(
                            color: palette.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (inbox.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 36),
                    child: EmptyState(
                      icon: Icons.notifications_none_rounded,
                      message: 'لسه مفيش تنبيهات.\n'
                          'أول ما يظهر خبر جديد في قسم مفعّله، '
                          'هيوصلك تنبيه ويظهر هنا.',
                    ),
                  )
                else
                  for (final item in inbox) ...[
                    _InboxTile(
                      item: item,
                      onTap: () {
                        cubit.markNotificationRead(item);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ArticleDetailScreen(
                              article: item.article,
                              sectionLabel: item.category.label,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.preferences,
    required this.onToggle,
    required this.onToggleQuietHours,
  });

  final NotificationPreferences preferences;
  final void Function(NotificationCategory category, bool enabled) onToggle;
  final void Function(bool enabled) onToggleQuietHours;

  IconData _iconFor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.breaking:
        return Icons.campaign_rounded;
      case NotificationCategory.sports:
        return Icons.sports_soccer_rounded;
      case NotificationCategory.health:
        return Icons.favorite_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border, width: 1.5),
        boxShadow: palette.softShadow,
      ),
      child: Column(
        children: [
          for (var i = 0; i < NotificationCategory.values.length; i++) ...[
            if (i > 0) Divider(color: palette.border, height: 1),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconFor(NotificationCategory.values[i]),
                  color: palette.primary,
                  size: 21,
                ),
              ),
              title: Text(
                NotificationCategory.values[i].label,
                style: DlwaqtiTextStyles.boldLabel(color: palette.ink)
                    .copyWith(fontSize: 15),
              ),
              subtitle: Text(
                NotificationCategory.values[i].description,
                style: DlwaqtiTextStyles.meta(color: palette.muted),
              ),
              value: preferences.isEnabled(NotificationCategory.values[i]),
              activeThumbColor: palette.onPrimary,
              activeTrackColor: palette.primary,
              onChanged: (enabled) =>
                  onToggle(NotificationCategory.values[i], enabled),
            ),
          ],
          Divider(color: palette.border, height: 1),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.nightlight_round,
                color: palette.primary,
                size: 21,
              ),
            ),
            title: Text(
              'ساعات الهدوء 🌙',
              style: DlwaqtiTextStyles.boldLabel(color: palette.ink)
                  .copyWith(fontSize: 15),
            ),
            subtitle: Text(
              'من 11 بالليل لـ 7 الصبح التنبيه يستنى في الصندوق '
              'من غير ما يزعجك',
              style: DlwaqtiTextStyles.meta(color: palette.muted),
            ),
            value: preferences.quietHoursEnabled,
            activeThumbColor: palette.onPrimary,
            activeTrackColor: palette.primary,
            onChanged: onToggleQuietHours,
          ),
        ],
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({required this.item, required this.onTap});

  final NotificationInboxItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final article = item.article;
    final meta = formatArticleMeta(
      sourceName: article.source?.name,
      publishedAt: article.publishedAt,
    );

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border, width: 1.5),
        boxShadow: palette.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ArticleImage(
                  imageUrl: article.urlToImage,
                  width: 66,
                  height: 66,
                  borderRadius: BorderRadius.circular(14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: palette.breakingRed.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.category.label,
                          style: DlwaqtiTextStyles.boldLabel(
                            color: palette.breakingRed,
                          ).copyWith(fontSize: 11),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        article.title ?? '',
                        textDirection:
                            detectArticleTextDirection(article.title),
                        style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (meta.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          meta,
                          style: DlwaqtiTextStyles.meta(color: palette.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (!item.isRead)
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsetsDirectional.only(start: 8, top: 4),
                    decoration: BoxDecoration(
                      color: palette.breakingRed,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
