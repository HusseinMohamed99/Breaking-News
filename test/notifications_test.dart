import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Article _article(String id, {String? title}) {
  return Article(
    title: title ?? 'خبر $id',
    url: 'https://example.com/$id',
    publishedAt: DateTime.utc(2026, 12, 8, 12),
  );
}

class _FakeNotificationService implements NotificationService {
  final List<Article> shown = <Article>[];
  bool permissionGranted = true;

  @override
  Future<void> initialize({
    void Function(Article article)? onNotificationTap,
  }) async {}

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> showHeadline({
    required NotificationCategory category,
    required Article article,
  }) async {
    shown.add(article);
  }
}

class _FakeNewsApiClient extends NewsApiClient {
  _FakeNewsApiClient(this.feeds);

  final List<List<Article>> feeds;
  int _call = 0;

  @override
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    final index = _call < feeds.length ? _call : feeds.length - 1;
    _call++;
    return feeds[index];
  }
}

void main() {
  group('checkForNewHeadline dedupe', () {
    test('first load only records a baseline, never notifies', () {
      final result = checkForNewHeadline(
        articles: [_article('1'), _article('2')],
        seenKeys: const <String>[],
      );

      expect(result.newArticle, isNull);
      expect(result.updatedSeenKeys, contains('https://example.com/1'));
    });

    test('same top headline again does not notify', () {
      final first = checkForNewHeadline(
        articles: [_article('1')],
        seenKeys: const <String>[],
      );
      final second = checkForNewHeadline(
        articles: [_article('1'), _article('2')],
        seenKeys: first.updatedSeenKeys,
      );

      expect(second.newArticle, isNull);
    });

    test('a genuinely new top headline notifies exactly that article', () {
      final first = checkForNewHeadline(
        articles: [_article('1')],
        seenKeys: const <String>[],
      );
      final second = checkForNewHeadline(
        articles: [_article('2'), _article('1')],
        seenKeys: first.updatedSeenKeys,
      );

      expect(second.newArticle?.url, 'https://example.com/2');
      expect(second.updatedSeenKeys.first, 'https://example.com/2');
    });

    test('empty or title-less feeds never notify', () {
      expect(
        checkForNewHeadline(
          articles: const <Article>[],
          seenKeys: const <String>['x'],
        ).newArticle,
        isNull,
      );
      expect(
        checkForNewHeadline(
          articles: const [Article(url: 'https://example.com/no-title')],
          seenKeys: const <String>['x'],
        ).newArticle,
        isNull,
      );
    });
  });

  group('NotificationPreferences', () {
    test('defaults: breaking on, sports and health off', () {
      const prefs = NotificationPreferences();
      expect(prefs.isEnabled(NotificationCategory.breaking), isTrue);
      expect(prefs.isEnabled(NotificationCategory.sports), isFalse);
      expect(prefs.isEnabled(NotificationCategory.health), isFalse);
    });

    test('encode/decode round-trips and corrupt data falls back', () {
      const prefs = NotificationPreferences(
        breaking: false,
        sports: true,
        health: true,
      );
      final decoded = NotificationPreferences.decode(prefs.encode());
      expect(decoded.breaking, isFalse);
      expect(decoded.sports, isTrue);
      expect(decoded.health, isTrue);

      expect(NotificationPreferences.decode('not json').breaking, isTrue);
      expect(NotificationPreferences.decode(null).breaking, isTrue);
    });

    test('Egypt category keys map to notification categories', () {
      expect(
        NotificationCategory.fromEgyptCategoryKey('all'),
        NotificationCategory.breaking,
      );
      expect(
        NotificationCategory.fromEgyptCategoryKey('sports'),
        NotificationCategory.sports,
      );
      expect(
        NotificationCategory.fromEgyptCategoryKey('health'),
        NotificationCategory.health,
      );
      expect(NotificationCategory.fromEgyptCategoryKey('business'), isNull);
    });
  });

  group('NewsCubit notifications', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await CacheHelper.init();
    });

    test('new headline creates one unread inbox item + one notification',
        () async {
      final service = _FakeNotificationService();
      final cubit = NewsCubit(
        apiClient: _FakeNewsApiClient([
          [_article('1')],
          [_article('2'), _article('1')],
          [_article('2'), _article('1')],
        ]),
        notificationService: service,
      );
      addTearDown(cubit.close);

      await cubit.loadEgyptFeed(forceRefresh: true);
      expect(cubit.notificationInbox, isEmpty);
      expect(service.shown, isEmpty);

      await cubit.loadEgyptFeed(forceRefresh: true);
      // The notification check runs unawaited after the feed emits.
      await Future<void>.delayed(Duration.zero);
      expect(cubit.notificationInbox, hasLength(1));
      expect(cubit.unreadNotificationCount, 1);
      expect(service.shown, hasLength(1));
      expect(service.shown.single.url, 'https://example.com/2');

      await cubit.loadEgyptFeed(forceRefresh: true);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.notificationInbox, hasLength(1));
      expect(service.shown, hasLength(1));

      await cubit.markAllNotificationsRead();
      expect(cubit.unreadNotificationCount, 0);
    });

    test('disabled category never notifies', () async {
      final service = _FakeNotificationService();
      final cubit = NewsCubit(
        apiClient: _FakeNewsApiClient([
          [_article('1')],
          [_article('2'), _article('1')],
        ]),
        notificationService: service,
      );
      addTearDown(cubit.close);

      await cubit.setNotificationCategory(
        NotificationCategory.breaking,
        false,
      );
      await cubit.loadEgyptFeed(forceRefresh: true);
      await cubit.loadEgyptFeed(forceRefresh: true);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.notificationInbox, isEmpty);
      expect(service.shown, isEmpty);
    });

    test('preferences and inbox persist across cubit instances', () async {
      final service = _FakeNotificationService();
      final cubit = NewsCubit(
        apiClient: _FakeNewsApiClient([
          [_article('1')],
          [_article('2'), _article('1')],
        ]),
        notificationService: service,
      );
      await cubit.setNotificationCategory(NotificationCategory.sports, true);
      await cubit.loadEgyptFeed(forceRefresh: true);
      await cubit.loadEgyptFeed(forceRefresh: true);
      await Future<void>.delayed(Duration.zero);
      await cubit.close();

      final restored = NewsCubit(
        apiClient: _FakeNewsApiClient([
          [_article('2')],
        ]),
        notificationService: service,
      );
      addTearDown(restored.close);
      expect(
        restored.notificationPreferences.isEnabled(NotificationCategory.sports),
        isTrue,
      );
      expect(restored.notificationInbox, hasLength(1));
      expect(restored.unreadNotificationCount, 1);
    });
  });
}
