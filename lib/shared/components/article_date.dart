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

/// Estimates reading time in Arabic from combined article text (~200 wpm).
String formatArabicReadTime({
  String? title,
  String? description,
  String? content,
}) {
  final combined = [title, description, content]
      .whereType<String>()
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .join(' ');
  final words =
      combined.isEmpty ? 0 : combined.split(RegExp(r'\s+')).length;
  final minutes = (words / 200).ceil().clamp(1, 60);
  if (minutes == 1) return 'وقت القراءة: دقيقة واحدة';
  if (minutes == 2) return 'وقت القراءة: دقيقتان';
  if (minutes <= 10) return 'وقت القراءة: $minutes دقائق';
  return 'وقت القراءة: $minutes دقيقة';
}

/// Returns a time-based Modern Standard Arabic greeting (`صباح الخير` before
/// noon, `مساء الخير` from noon onward).
String arabicGreeting([DateTime? now]) {
  final current = now ?? DateTime.now();
  return current.hour < 12 ? 'صباح الخير' : 'مساء الخير';
}

/// Strips NewsAPI's `[+N chars]` truncation marker from article body text.
String cleanArticleContent(String? content) {
  if (content == null) return '';
  return content
      .replaceAll(RegExp(r'\s*\[\+\d+\s*chars\]\s*$'), '')
      .trim();
}
