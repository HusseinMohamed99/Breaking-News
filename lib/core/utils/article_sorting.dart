import 'package:breaking_news/shared/models/article.dart';

/// How the saved-articles list is ordered.
enum SavedSort {
  recentlySaved('الأحدث حفظاً'),
  oldestSaved('الأقدم حفظاً'),
  newestPublished('الأحدث نشراً');

  const SavedSort(this.label);

  final String label;
}

/// Filters saved articles by a free-text query over title and source name.
/// An empty query returns the list unchanged.
List<Article> filterSavedArticles(List<Article> articles, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return List<Article>.from(articles);
  return articles.where((article) {
    final title = article.title?.toLowerCase() ?? '';
    final source = article.source?.name?.toLowerCase() ?? '';
    return title.contains(normalized) || source.contains(normalized);
  }).toList();
}

/// Returns a sorted copy; the stored bookmark order is never mutated.
/// Bookmarks are stored newest-first, so [SavedSort.recentlySaved] keeps
/// the stored order and [SavedSort.oldestSaved] reverses it.
List<Article> sortSavedArticles(List<Article> articles, SavedSort sort) {
  final sorted = List<Article>.from(articles);
  switch (sort) {
    case SavedSort.recentlySaved:
      return sorted;
    case SavedSort.oldestSaved:
      return sorted.reversed.toList();
    case SavedSort.newestPublished:
      sorted.sort((a, b) {
        final aDate = a.publishedAt;
        final bDate = b.publishedAt;
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
      return sorted;
  }
}

/// One entry in the reading history: the article plus when it was opened.
class ReadingHistoryEntry {
  const ReadingHistoryEntry({required this.article, required this.readAt});

  final Article article;
  final DateTime readAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'article': article.toJson(),
      'readAt': readAt.toIso8601String(),
    };
  }

  factory ReadingHistoryEntry.fromJson(Map<String, dynamic> json) {
    final articleJson = json['article'];
    return ReadingHistoryEntry(
      article: articleJson is Map
          ? Article.fromJson(Map<String, dynamic>.from(articleJson))
          : const Article(),
      readAt: DateTime.tryParse(json['readAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Records [article] at the front of [history], removing any older entry
/// for the same article and capping the list length.
List<ReadingHistoryEntry> recordReadingHistory(
  List<ReadingHistoryEntry> history,
  Article article, {
  required DateTime readAt,
  int maxEntries = 50,
}) {
  final key = article.bookmarkKey;
  final updated = <ReadingHistoryEntry>[
    ReadingHistoryEntry(article: article, readAt: readAt),
    ...history.where((entry) => entry.article.bookmarkKey != key),
  ];
  if (updated.length > maxEntries) {
    return updated.sublist(0, maxEntries);
  }
  return updated;
}

/// Article font-size steps offered in the article screen. Persisted as the
/// scale value itself so older installs keep working if steps change.
class ArticleFontScale {
  const ArticleFontScale._();

  static const List<double> steps = <double>[0.9, 1.0, 1.15, 1.3];
  static const double defaultScale = 1.0;

  /// Snaps an arbitrary stored value to the nearest supported step.
  static double normalize(double? value) {
    if (value == null) return defaultScale;
    var nearest = steps.first;
    for (final step in steps) {
      if ((step - value).abs() < (nearest - value).abs()) {
        nearest = step;
      }
    }
    return nearest;
  }

  static double stepUp(double current) {
    final index = steps.indexOf(normalize(current));
    if (index < 0 || index >= steps.length - 1) return steps.last;
    return steps[index + 1];
  }

  static double stepDown(double current) {
    final index = steps.indexOf(normalize(current));
    if (index <= 0) return steps.first;
    return steps[index - 1];
  }
}
