/// Formats an article's [publishedAt] timestamp into concise Modern Standard
/// Arabic relative time (or an ISO date fallback when older than a week).
String formatArabicTimeAgo(DateTime? date, {DateTime? now}) {
  if (date == null) return '';
  final reference = (now ?? DateTime.now()).toUtc();
  final target = date.toUtc();
  final diff = reference.difference(target);

  if (diff.isNegative || diff.inMinutes < 1) {
    return 'الآن';
  }
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    if (m == 1) return 'منذ دقيقة';
    if (m == 2) return 'منذ دقيقتين';
    if (m <= 10) return 'منذ $m دقائق';
    return 'منذ $m دقيقة';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    if (h == 1) return 'منذ ساعة';
    if (h == 2) return 'منذ ساعتين';
    if (h <= 10) return 'منذ $h ساعات';
    return 'منذ $h ساعة';
  }
  if (diff.inDays < 7) {
    final d = diff.inDays;
    if (d == 1) return 'منذ يوم';
    if (d == 2) return 'منذ يومين';
    return 'منذ $d أيام';
  }
  return target.toLocal().toString().substring(0, 10);
}

/// Joins non-empty source name and formatted time-ago metadata with a bullet.
String formatArticleMeta({String? sourceName, DateTime? publishedAt}) {
  final source = sourceName?.trim() ?? '';
  final timeAgo = formatArabicTimeAgo(publishedAt);
  if (source.isNotEmpty && timeAgo.isNotEmpty) {
    return '$source • $timeAgo';
  }
  return source.isNotEmpty ? source : timeAgo;
}
