import 'dart:convert';

import 'package:breaking_news/shared/models/article.dart';

/// A persisted snapshot of one feed: its articles and when they were
/// fetched, so the app can show real headlines offline with an honest
/// «آخر تحديث» timestamp instead of an error screen.
class CachedFeed {
  const CachedFeed({required this.articles, required this.savedAt});

  final List<Article> articles;
  final DateTime savedAt;

  bool get isEmpty => articles.isEmpty;

  String encode() {
    return jsonEncode(<String, dynamic>{
      'savedAt': savedAt.toIso8601String(),
      'articles': articles.map((article) => article.toJson()).toList(),
    });
  }

  static CachedFeed? decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final savedAt = DateTime.tryParse(decoded['savedAt'] as String? ?? '');
      final articlesJson = decoded['articles'];
      if (savedAt == null || articlesJson is! List) return null;
      final articles = articlesJson
          .whereType<Map>()
          .map(
            (item) => Article.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
      if (articles.isEmpty) return null;
      return CachedFeed(articles: articles, savedAt: savedAt);
    } catch (_) {
      return null;
    }
  }
}

/// Storage keys for per-section feed snapshots.
class FeedCacheKeys {
  const FeedCacheKeys._();

  static String egypt(String categoryKey) => 'feed_cache_egypt_$categoryKey';
  static const String arabWorld = 'feed_cache_arab_world';
  static String arabSource(String sourceId) =>
      'feed_cache_arab_source_$sourceId';
  static const String world = 'feed_cache_world';
}
