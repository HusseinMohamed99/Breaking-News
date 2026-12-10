import 'dart:convert';

import 'package:breaking_news/shared/models/article.dart';

/// Notification categories the user can toggle. Each maps to a real Egypt
/// feed the app already loads — notifications are only ever generated from
/// genuinely new headlines in those feeds.
enum NotificationCategory {
  breaking('breaking', 'عاجل', 'أحدث خبر في مصر أول ما يظهر'),
  sports('sports', 'رياضة', 'جديد أخبار الرياضة المصرية'),
  health('health', 'صحة', 'جديد أخبار الصحة في مصر');

  const NotificationCategory(this.key, this.label, this.description);

  final String key;
  final String label;
  final String description;

  static NotificationCategory? fromKey(String key) {
    for (final category in values) {
      if (category.key == key) return category;
    }
    return null;
  }

  /// Maps an Egypt feed category key (`all`/`sports`/`health`) to the
  /// notification category watching it, or `null` when unwatched.
  static NotificationCategory? fromEgyptCategoryKey(String key) {
    switch (key) {
      case 'all':
        return NotificationCategory.breaking;
      case 'sports':
        return NotificationCategory.sports;
      case 'health':
        return NotificationCategory.health;
      default:
        return null;
    }
  }
}

/// Persisted on/off choices per [NotificationCategory].
class NotificationPreferences {
  const NotificationPreferences({
    this.breaking = true,
    this.sports = false,
    this.health = false,
    this.quietHoursEnabled = false,
    this.quietStartHour = 23,
    this.quietEndHour = 7,
  });

  final bool breaking;
  final bool sports;
  final bool health;

  /// When on, headline alerts wait silently in the inbox between
  /// [quietStartHour] and [quietEndHour] (local time, wraps midnight).
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietEndHour;

  bool isQuietAt(DateTime time) {
    if (!quietHoursEnabled) return false;
    final hour = time.hour;
    if (quietStartHour == quietEndHour) return false;
    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }
    return hour >= quietStartHour || hour < quietEndHour;
  }

  bool isEnabled(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.breaking:
        return breaking;
      case NotificationCategory.sports:
        return sports;
      case NotificationCategory.health:
        return health;
    }
  }

  NotificationPreferences copyWith({
    bool? breaking,
    bool? sports,
    bool? health,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietEndHour,
  }) {
    return NotificationPreferences(
      breaking: breaking ?? this.breaking,
      sports: sports ?? this.sports,
      health: health ?? this.health,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietEndHour: quietEndHour ?? this.quietEndHour,
    );
  }

  NotificationPreferences withCategory(
    NotificationCategory category,
    bool enabled,
  ) {
    switch (category) {
      case NotificationCategory.breaking:
        return copyWith(breaking: enabled);
      case NotificationCategory.sports:
        return copyWith(sports: enabled);
      case NotificationCategory.health:
        return copyWith(health: enabled);
    }
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'breaking': breaking,
      'sports': sports,
      'health': health,
      'quietHoursEnabled': quietHoursEnabled,
      'quietStartHour': quietStartHour,
      'quietEndHour': quietEndHour,
    };
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      breaking: json['breaking'] as bool? ?? true,
      sports: json['sports'] as bool? ?? false,
      health: json['health'] as bool? ?? false,
      quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? false,
      quietStartHour: json['quietStartHour'] as int? ?? 23,
      quietEndHour: json['quietEndHour'] as int? ?? 7,
    );
  }

  static NotificationPreferences decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const NotificationPreferences();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return NotificationPreferences.fromJson(decoded);
      }
      if (decoded is Map) {
        return NotificationPreferences.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
    } catch (_) {
      // Fall through to defaults on corrupt storage.
    }
    return const NotificationPreferences();
  }

  String encode() => jsonEncode(toJson());
}

/// One delivered headline notification kept in the in-app inbox.
class NotificationInboxItem {
  const NotificationInboxItem({
    required this.article,
    required this.category,
    required this.receivedAt,
    this.isRead = false,
  });

  final Article article;
  final NotificationCategory category;
  final DateTime receivedAt;
  final bool isRead;

  String get key => article.bookmarkKey;

  NotificationInboxItem copyWith({bool? isRead}) {
    return NotificationInboxItem(
      article: article,
      category: category,
      receivedAt: receivedAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'article': article.toJson(),
      'category': category.key,
      'receivedAt': receivedAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory NotificationInboxItem.fromJson(Map<String, dynamic> json) {
    final articleJson = json['article'];
    return NotificationInboxItem(
      article: articleJson is Map
          ? Article.fromJson(Map<String, dynamic>.from(articleJson))
          : const Article(),
      category:
          NotificationCategory.fromKey(json['category'] as String? ?? '') ??
              NotificationCategory.breaking,
      receivedAt: DateTime.tryParse(json['receivedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  static List<NotificationInboxItem> decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return <NotificationInboxItem>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <NotificationInboxItem>[];
      return decoded
          .whereType<Map>()
          .map(
            (item) => NotificationInboxItem.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } catch (_) {
      return <NotificationInboxItem>[];
    }
  }

  static String encodeList(List<NotificationInboxItem> items) {
    return jsonEncode(items.map((item) => item.toJson()).toList());
  }
}

/// Outcome of checking a freshly loaded feed against the headlines the
/// user has already seen for one category.
class HeadlineCheckResult {
  const HeadlineCheckResult({
    required this.updatedSeenKeys,
    this.newArticle,
  });

  /// Seen keys after this check, newest first, capped.
  final List<String> updatedSeenKeys;

  /// The genuinely new top headline to notify about, or `null` when the
  /// feed top was already seen or this was the first (baseline) load.
  final Article? newArticle;
}

/// Pure dedupe logic: a notification fires only when the feed's top
/// headline key was never seen before. The first ever load only records a
/// baseline so opening the app never spams old headlines as "new".
HeadlineCheckResult checkForNewHeadline({
  required List<Article> articles,
  required List<String> seenKeys,
  int maxSeenKeys = 100,
}) {
  final usable = articles
      .where((article) => (article.title?.trim().isNotEmpty ?? false))
      .toList();
  if (usable.isEmpty) {
    return HeadlineCheckResult(updatedSeenKeys: seenKeys);
  }

  final topKeys = usable.take(10).map((a) => a.bookmarkKey).toList();

  if (seenKeys.isEmpty) {
    return HeadlineCheckResult(
      updatedSeenKeys: _mergeSeenKeys(topKeys, seenKeys, maxSeenKeys),
    );
  }

  final top = usable.first;
  if (seenKeys.contains(top.bookmarkKey)) {
    return HeadlineCheckResult(
      updatedSeenKeys: _mergeSeenKeys(topKeys, seenKeys, maxSeenKeys),
    );
  }

  return HeadlineCheckResult(
    updatedSeenKeys: _mergeSeenKeys(topKeys, seenKeys, maxSeenKeys),
    newArticle: top,
  );
}

List<String> _mergeSeenKeys(
  List<String> newest,
  List<String> existing,
  int maxSeenKeys,
) {
  final merged = <String>[];
  for (final key in [...newest, ...existing]) {
    if (!merged.contains(key)) merged.add(key);
    if (merged.length >= maxSeenKeys) break;
  }
  return merged;
}
