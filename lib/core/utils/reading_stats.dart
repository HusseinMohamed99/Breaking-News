import 'package:breaking_news/core/utils/article_sorting.dart';

/// Honest reading statistics computed from the local reading history —
/// real counts only, nothing estimated or invented.
class ReadingStats {
  const ReadingStats({
    required this.totalRead,
    required this.readToday,
    required this.streakDays,
  });

  /// Articles in the history (capped by the history limit).
  final int totalRead;

  /// Articles opened today (local time).
  final int readToday;

  /// Consecutive days with at least one article opened, counting back
  /// from today (or yesterday, so an unopened morning keeps the streak).
  final int streakDays;
}

ReadingStats computeReadingStats(
  List<ReadingHistoryEntry> history, {
  DateTime? now,
}) {
  final today = _dateOnly(now ?? DateTime.now());
  final readDays = <DateTime>{};
  var readToday = 0;
  for (final entry in history) {
    final day = _dateOnly(entry.readAt);
    readDays.add(day);
    if (day == today) readToday++;
  }

  var cursor = readDays.contains(today)
      ? today
      : today.subtract(const Duration(days: 1));
  var streak = 0;
  while (readDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return ReadingStats(
    totalRead: history.length,
    readToday: readToday,
    streakDays: streak,
  );
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);
