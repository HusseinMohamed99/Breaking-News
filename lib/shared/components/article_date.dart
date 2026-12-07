import 'dart:ui' show TextDirection;

/// Formats an article's [publishedAt] timestamp into concise Modern Standard
/// Arabic relative time with proper singular, dual (`2`), plural (`3..10`),
/// and singular-accusative (`11+`) noun forms, falling back to `YYYY-MM-DD`
/// after 30 days.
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
  if (diff.inDays <= 30) {
    final d = diff.inDays;
    if (d == 1) return 'منذ يوم';
    if (d == 2) return 'منذ يومين';
    if (d <= 10) return 'منذ $d أيام';
    return 'منذ $d يوماً';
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

final RegExp _arabicChars = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]');
final RegExp _latinChars = RegExp(r'[A-Za-z]');

/// Detects headline reading direction from article text so English headlines
/// in the World section (or mixed search) lay out LTR inside the RTL app.
TextDirection detectArticleTextDirection(String? text) {
  final value = text?.trim() ?? '';
  if (value.isEmpty) return TextDirection.rtl;
  if (_arabicChars.hasMatch(value)) return TextDirection.rtl;
  if (_latinChars.hasMatch(value)) return TextDirection.ltr;
  return TextDirection.rtl;
}
