import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/core/utils/article_feed_quality.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Article _a(String id, {String? title, String? source, DateTime? at}) {
  return Article(
    title: title ?? 'خبر $id',
    source: source == null ? null : Source(name: source),
    url: 'https://example.com/$id',
    publishedAt: at,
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

/// Serves full pages of generated articles so pagination can be tested
/// without the network. Page N contains ids `pN-0..pN-19`.
class _PagingApiClient extends NewsApiClient {
  final List<int> requestedPages = <int>[];

  @override
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    requestedPages.add(page);
    if (page >= 3) {
      return <Article>[_a('last', title: 'آخر خبر')];
    }
    return List<Article>.generate(
      pageSize,
      (i) => _a('p$page-$i', title: 'خبر صفحة $page رقم $i'),
    );
  }
}

void main() {
  group('dedupeArticles', () {
    test('removes same-url and same-title duplicates, keeps order', () {
      final result = dedupeArticles(<Article>[
        _a('1', title: 'الدهب يرتفع'),
        _a('1', title: 'عنوان مختلف'),
        _a('2', title: 'الدهب يرتفع'),
        _a('3', title: 'خبر تاني'),
      ]);
      expect(result.map((a) => a.url), <String>[
        'https://example.com/1',
        'https://example.com/3',
      ]);
    });
  });

  group('relatedArticles', () {
    test('same source first, excludes self and duplicates', () {
      final self = _a('self', title: 'المقال', source: 'مصدر أ');
      final pool = <Article>[
        self,
        _a('x', title: 'المقال'),
        _a('1', title: 'من مصدر تاني', source: 'مصدر ب'),
        _a('2',
            title: 'من نفس المصدر',
            source: 'مصدر أ',
            at: DateTime(2026, 12, 9)),
        _a('3',
            title: 'أحدث من نفس المصدر',
            source: 'مصدر أ',
            at: DateTime(2026, 12, 10)),
      ];
      final related = relatedArticles(self, pool);
      expect(related.map((a) => a.title), <String>[
        'أحدث من نفس المصدر',
        'من نفس المصدر',
        'من مصدر تاني',
      ]);
    });

    test('empty pool yields nothing instead of invented content', () {
      expect(relatedArticles(_a('s'), const <Article>[]), isEmpty);
    });
  });

  group('Egypt pagination', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await CacheHelper.init();
    });

    test('load more appends pages until a short page ends it', () async {
      final api = _PagingApiClient();
      final cubit = NewsCubit(
        apiClient: api,
        notificationService: _NoopNotificationService(),
      );

      await cubit.loadEgyptFeed(forceRefresh: true);
      expect(cubit.egyptArticles, hasLength(NewsCubit.feedPageSize));
      expect(cubit.egyptHasMore, isTrue);

      await cubit.loadMoreEgypt();
      expect(cubit.egyptArticles, hasLength(NewsCubit.feedPageSize * 2));
      expect(cubit.egyptHasMore, isTrue);

      await cubit.loadMoreEgypt();
      expect(
        cubit.egyptArticles,
        hasLength(NewsCubit.feedPageSize * 2 + 1),
      );
      expect(cubit.egyptHasMore, isFalse);
      expect(api.requestedPages, <int>[1, 2, 3]);
      await cubit.close();
    });
  });
}
