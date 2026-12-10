import 'package:breaking_news/core/services/cache/feed_cache.dart';
import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/core/utils/article_sorting.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Article _article(
  String id, {
  String? title,
  String? source,
  DateTime? publishedAt,
}) {
  return Article(
    title: title ?? 'خبر $id',
    source: source == null ? null : Source(name: source),
    url: 'https://example.com/$id',
    publishedAt: publishedAt,
  );
}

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

class _FailingNewsApiClient extends NewsApiClient {
  @override
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    throw StateError('offline');
  }
}

class _RecordingSearchClient extends NewsApiClient {
  String? lastSortBy;

  @override
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    lastSortBy = sortBy;
    return <Article>[_article('1')];
  }
}

void main() {
  group('saved filter and sort', () {
    final articles = <Article>[
      _article('1',
          title: 'الأهلي يفوز',
          source: 'مصدر أ',
          publishedAt: DateTime.utc(2026, 12, 1)),
      _article('2',
          title: 'الطقس اليوم',
          source: 'مصدر ب',
          publishedAt: DateTime.utc(2026, 12, 5)),
      _article('3', title: 'الزمالك يتعادل', source: 'مصدر أ'),
    ];

    test('filter matches title and source, empty query keeps all', () {
      expect(filterSavedArticles(articles, ''), hasLength(3));
      expect(filterSavedArticles(articles, 'الأهلي'), hasLength(1));
      expect(filterSavedArticles(articles, 'مصدر أ'), hasLength(2));
      expect(filterSavedArticles(articles, 'غير موجود'), isEmpty);
    });

    test('sorts without mutating stored order', () {
      expect(
        sortSavedArticles(articles, SavedSort.recentlySaved).map((a) => a.url),
        articles.map((a) => a.url),
      );
      expect(
        sortSavedArticles(articles, SavedSort.oldestSaved).first.url,
        'https://example.com/3',
      );
      final byPublished =
          sortSavedArticles(articles, SavedSort.newestPublished);
      expect(byPublished.first.url, 'https://example.com/2');
      expect(byPublished.last.url, 'https://example.com/3');
      expect(articles.first.url, 'https://example.com/1');
    });
  });

  group('reading history', () {
    test('records newest first, dedupes and caps', () {
      var history = <ReadingHistoryEntry>[];
      history = recordReadingHistory(
        history,
        _article('1'),
        readAt: DateTime.utc(2026, 12, 8, 10),
      );
      history = recordReadingHistory(
        history,
        _article('2'),
        readAt: DateTime.utc(2026, 12, 8, 11),
      );
      history = recordReadingHistory(
        history,
        _article('1'),
        readAt: DateTime.utc(2026, 12, 8, 12),
      );

      expect(history, hasLength(2));
      expect(history.first.article.url, 'https://example.com/1');
      expect(history.first.readAt, DateTime.utc(2026, 12, 8, 12));
    });
  });

  group('article font scale', () {
    test('normalizes and steps within bounds', () {
      expect(ArticleFontScale.normalize(null), 1.0);
      expect(ArticleFontScale.normalize(1.12), 1.15);
      expect(ArticleFontScale.normalize(9), 1.3);
      expect(ArticleFontScale.stepUp(1.0), 1.15);
      expect(ArticleFontScale.stepUp(1.3), 1.3);
      expect(ArticleFontScale.stepDown(1.0), 0.9);
      expect(ArticleFontScale.stepDown(0.9), 0.9);
    });
  });

  group('feed cache', () {
    test('encode/decode round-trips articles and timestamp', () {
      final feed = CachedFeed(
        articles: [_article('1'), _article('2')],
        savedAt: DateTime.utc(2026, 12, 8, 9, 30),
      );
      final decoded = CachedFeed.decode(feed.encode());
      expect(decoded, isNotNull);
      expect(decoded!.articles, hasLength(2));
      expect(decoded.savedAt, DateTime.utc(2026, 12, 8, 9, 30));
      expect(CachedFeed.decode('broken'), isNull);
      expect(CachedFeed.decode(null), isNull);
    });
  });

  group('NewsCubit features', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await CacheHelper.init();
    });

    test('offline load falls back to the saved snapshot, labeled', () async {
      final snapshot = CachedFeed(
        articles: [_article('cached')],
        savedAt: DateTime.utc(2026, 12, 8, 8),
      );
      await CacheHelper.putString(
        key: FeedCacheKeys.egypt('all'),
        value: snapshot.encode(),
      );

      final cubit = NewsCubit(
        apiClient: _FailingNewsApiClient(),
        notificationService: _NoopNotificationService(),
      );
      addTearDown(cubit.close);

      await cubit.loadEgyptFeed(forceRefresh: true);

      expect(cubit.egyptArticles, hasLength(1));
      expect(cubit.egyptError, isNull);
      expect(cubit.activeFeedFromCache, isTrue);
      expect(cubit.activeFeedUpdatedAt, DateTime.utc(2026, 12, 8, 8));
    });

    test('search sort reaches the API client', () async {
      final client = _RecordingSearchClient();
      final cubit = NewsCubit(
        apiClient: client,
        notificationService: _NoopNotificationService(),
      );
      addTearDown(cubit.close);

      cubit.setSearchSort('relevancy', currentQuery: 'مصر');
      await Future<void>.delayed(Duration.zero);

      expect(cubit.searchSortBy, 'relevancy');
      expect(client.lastSortBy, 'relevancy');
    });

    test('history and font scale persist across instances', () async {
      final cubit = NewsCubit(
        apiClient: _FailingNewsApiClient(),
        notificationService: _NoopNotificationService(),
      );
      await cubit.recordArticleRead(_article('1'));
      await cubit.setArticleFontScale(1.15);
      await cubit.close();

      final restored = NewsCubit(
        apiClient: _FailingNewsApiClient(),
        notificationService: _NoopNotificationService(),
      );
      addTearDown(restored.close);
      expect(restored.readingHistory, hasLength(1));
      expect(restored.articleFontScale, 1.15);

      await restored.clearReadingHistory();
      expect(restored.readingHistory, isEmpty);
    });
  });
}
