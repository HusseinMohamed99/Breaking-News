import 'package:breaking_news/core/preferences/followed_topics.dart';
import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/core/utils/article_sorting.dart';
import 'package:breaking_news/core/utils/reading_stats.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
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

class _QueryCaptureApiClient extends NewsApiClient {
  String? lastQuery;

  @override
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    lastQuery = query;
    return <Article>[
      const Article(title: 'خبر اهتمامات', url: 'https://example.com/i1'),
    ];
  }
}

void main() {
  group('buildInterestsQuery', () {
    test('null when following nothing', () {
      expect(
        buildInterestsQuery(followedKeys: const [], customTopics: const []),
        isNull,
      );
    });

    test('combines presets and custom topics with OR', () {
      final query = buildInterestsQuery(
        followedKeys: const ['ahly', 'gold'],
        customTopics: const ['أسعار الشقق'],
      );
      expect(query, contains('الأهلي'));
      expect(query, contains('الذهب'));
      expect(query, contains('أسعار الشقق'));
      expect(query, contains(' OR '));
    });
  });

  group('computeReadingStats', () {
    ReadingHistoryEntry entry(DateTime at) => ReadingHistoryEntry(
          article: Article(title: 'خبر', url: 'https://e.com/${at.day}'),
          readAt: at,
        );

    test('counts today, total and streak', () {
      final now = DateTime(2026, 12, 10, 12);
      final stats = computeReadingStats(
        <ReadingHistoryEntry>[
          entry(DateTime(2026, 12, 10, 9)),
          entry(DateTime(2026, 12, 10, 10)),
          entry(DateTime(2026, 12, 9, 20)),
          entry(DateTime(2026, 12, 8, 20)),
          entry(DateTime(2026, 12, 5, 20)),
        ],
        now: now,
      );
      expect(stats.readToday, 2);
      expect(stats.totalRead, 5);
      expect(stats.streakDays, 3);
    });

    test('streak survives an unopened morning', () {
      final stats = computeReadingStats(
        <ReadingHistoryEntry>[entry(DateTime(2026, 12, 9, 20))],
        now: DateTime(2026, 12, 10, 8),
      );
      expect(stats.readToday, 0);
      expect(stats.streakDays, 1);
    });
  });

  group('quiet hours', () {
    test('wraps midnight and respects the toggle', () {
      const prefs = NotificationPreferences(quietHoursEnabled: true);
      expect(prefs.isQuietAt(DateTime(2026, 12, 10, 23, 30)), isTrue);
      expect(prefs.isQuietAt(DateTime(2026, 12, 10, 3)), isTrue);
      expect(prefs.isQuietAt(DateTime(2026, 12, 10, 12)), isFalse);
      const off = NotificationPreferences();
      expect(off.isQuietAt(DateTime(2026, 12, 10, 3)), isFalse);
    });

    test('round-trips through storage encoding', () {
      const prefs = NotificationPreferences(quietHoursEnabled: true);
      final restored = NotificationPreferences.decode(prefs.encode());
      expect(restored.quietHoursEnabled, isTrue);
      expect(restored.quietStartHour, 23);
      expect(restored.quietEndHour, 7);
    });
  });

  group('interests cubit', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await CacheHelper.init();
    });

    test('following a topic persists and loads its feed', () async {
      final api = _QueryCaptureApiClient();
      final cubit = NewsCubit(
        apiClient: api,
        notificationService: _NoopNotificationService(),
      );
      expect(cubit.followsAnyTopic, isFalse);

      await cubit.toggleFollowedTopic('ahly');
      // toggle triggers the feed load unawaited; let it land.
      await Future<void>.delayed(Duration.zero);
      expect(cubit.isFollowingTopic('ahly'), isTrue);
      expect(api.lastQuery, contains('الأهلي'));
      expect(cubit.interestsArticles, hasLength(1));

      final restored = NewsCubit(
        apiClient: api,
        notificationService: _NoopNotificationService(),
      );
      expect(restored.isFollowingTopic('ahly'), isTrue);
      await cubit.close();
      await restored.close();
    });

    test('saved export text lists titles and links', () async {
      final cubit = NewsCubit(
        notificationService: _NoopNotificationService(),
      );
      expect(cubit.buildSavedExportText(), isEmpty);
      await cubit.toggleBookmark(
        const Article(
          title: 'خبر محفوظ',
          url: 'https://example.com/saved',
        ),
      );
      final text = cubit.buildSavedExportText();
      expect(text, contains('خبر محفوظ'));
      expect(text, contains('https://example.com/saved'));
      await cubit.close();
    });
  });
}
