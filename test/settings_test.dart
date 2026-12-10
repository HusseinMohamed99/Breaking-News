import 'package:breaking_news/core/preferences/app_theme_preference.dart';
import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/modules/settings/settings_screen.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/l10n/arabic_localizations.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/styles/dlwaqti_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotificationService implements NotificationService {
  @override
  Future<void> initialize({
    void Function(Article article)? onNotificationTap,
  }) async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> showHeadline({
    required NotificationCategory category,
    required Article article,
  }) async {}
}

void main() {
  group('AppThemePreference.decode', () {
    test('defaults to system on a fresh install', () {
      expect(AppThemePreference.decode(null), AppThemePreference.system);
      expect(AppThemePreference.decode('junk'), AppThemePreference.system);
    });

    test('migrates the legacy isDark boolean', () {
      expect(
        AppThemePreference.decode(null, legacyIsDark: true),
        AppThemePreference.dark,
      );
      expect(
        AppThemePreference.decode(null, legacyIsDark: false),
        AppThemePreference.light,
      );
    });

    test('stored value wins over the legacy boolean', () {
      expect(
        AppThemePreference.decode('system', legacyIsDark: true),
        AppThemePreference.system,
      );
    });
  });

  group('Settings', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await CacheHelper.init();
    });

    test('theme preference persists and survives a new cubit', () async {
      final cubit = NewsCubit(
        notificationService: _NoopNotificationService(),
      );
      expect(cubit.themePreference, AppThemePreference.system);

      await cubit.setThemePreference(AppThemePreference.dark);
      expect(cubit.isDark, isTrue);
      expect(
        CacheHelper.getString(key: NewsCubit.themePreferenceKey),
        'dark',
      );

      final restored = NewsCubit(
        notificationService: _NoopNotificationService(),
      );
      expect(restored.themePreference, AppThemePreference.dark);
      await cubit.close();
      await restored.close();
    });

    test('clearSavedArticles empties bookmarks and persists', () async {
      final cubit = NewsCubit(
        notificationService: _NoopNotificationService(),
      );
      await cubit.toggleBookmark(
        const Article(title: 'خبر', url: 'https://example.com/1'),
      );
      expect(cubit.savedArticles, hasLength(1));

      await cubit.clearSavedArticles();
      expect(cubit.savedArticles, isEmpty);
      expect(
        NewsCubit.decodeSavedArticles(
          CacheHelper.getString(key: NewsCubit.savedArticlesKey),
        ),
        isEmpty,
      );
      await cubit.close();
    });

    testWidgets('settings screen renders and switches appearance',
        (tester) async {
      final cubit = NewsCubit(
        notificationService: _NoopNotificationService(),
      );
      await tester.pumpWidget(
        BlocProvider<NewsCubit>.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: DlwaqtiTheme.light,
            home: const SettingsScreen(),
          ),
        ),
      );

      expect(find.text('الإعدادات'), findsWidgets);
      expect(find.text('حسب الجهاز'), findsOneWidget);
      expect(find.text('حجم خط المقال'), findsOneWidget);

      await tester.tap(find.text('غامق'));
      await tester.pump();
      expect(cubit.themePreference, AppThemePreference.dark);
      await cubit.close();
    });
  });
}
