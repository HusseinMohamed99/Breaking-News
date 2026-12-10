import 'package:breaking_news/shared/models/article.dart';

/// Feed-quality helpers: the same story often arrives from several
/// outlets (or twice from one), and a daily-use feed must not show it
/// twice or end after the first page.

String _normalizedTitle(Article article) {
  return (article.title ?? '')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// Removes duplicates by article key first, then by normalized title,
/// keeping the first (freshest, since feeds are newest-first) copy.
List<Article> dedupeArticles(List<Article> articles) {
  final seenKeys = <String>{};
  final seenTitles = <String>{};
  final result = <Article>[];
  for (final article in articles) {
    final key = article.bookmarkKey;
    final title = _normalizedTitle(article);
    if (seenKeys.contains(key)) continue;
    if (title.isNotEmpty && seenTitles.contains(title)) continue;
    seenKeys.add(key);
    if (title.isNotEmpty) seenTitles.add(title);
    result.add(article);
  }
  return result;
}

/// Picks up to [limit] related articles for [article] from [pool]:
/// same-source stories first, then the rest, newest first. The article
/// itself and duplicates never appear. Only real loaded articles are
/// used — nothing is invented when the pool is thin.
List<Article> relatedArticles(
  Article article,
  List<Article> pool, {
  int limit = 5,
}) {
  final selfKey = article.bookmarkKey;
  final selfTitle = _normalizedTitle(article);
  final sourceName = article.source?.name?.trim().toLowerCase() ?? '';

  final candidates = dedupeArticles(pool).where((candidate) {
    if (candidate.bookmarkKey == selfKey) return false;
    if (selfTitle.isNotEmpty && _normalizedTitle(candidate) == selfTitle) {
      return false;
    }
    return (candidate.title?.trim().isNotEmpty ?? false);
  }).toList();

  int byDateDesc(Article a, Article b) {
    final aDate = a.publishedAt;
    final bDate = b.publishedAt;
    if (aDate == null && bDate == null) return 0;
    if (aDate == null) return 1;
    if (bDate == null) return -1;
    return bDate.compareTo(aDate);
  }

  final sameSource = candidates
      .where(
        (candidate) =>
            sourceName.isNotEmpty &&
            (candidate.source?.name?.trim().toLowerCase() ?? '') == sourceName,
      )
      .toList()
    ..sort(byDateDesc);
  final others = candidates
      .where((candidate) => !sameSource.contains(candidate))
      .toList()
    ..sort(byDateDesc);

  return <Article>[...sameSource, ...others].take(limit).toList();
}
