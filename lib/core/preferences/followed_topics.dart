/// Followed topics («اهتماماتي»): preset Arabic topics plus the user's
/// own keywords, combined into one `everything` query for a personal
/// feed. Stored locally only — no account, no tracking.
class FollowedTopic {
  const FollowedTopic({
    required this.key,
    required this.label,
    required this.emoji,
    required this.query,
  });

  final String key;
  final String label;
  final String emoji;

  /// NewsAPI `q` fragment for this topic (Arabic keywords).
  final String query;
}

/// Preset topics a daily Egyptian reader plausibly follows. Queries are
/// keyword-based like the Egypt feed (never `top-headlines?country=eg`).
const List<FollowedTopic> presetTopics = <FollowedTopic>[
  FollowedTopic(
    key: 'ahly',
    label: 'الأهلي',
    emoji: '🦅',
    query: 'الأهلي',
  ),
  FollowedTopic(
    key: 'zamalek',
    label: 'الزمالك',
    emoji: '🏹',
    query: 'الزمالك',
  ),
  FollowedTopic(
    key: 'egypt_team',
    label: 'منتخب مصر',
    emoji: '🇪🇬',
    query: '"منتخب مصر"',
  ),
  FollowedTopic(
    key: 'gold',
    label: 'الدهب',
    emoji: '🪙',
    query: 'الذهب OR الدهب',
  ),
  FollowedTopic(
    key: 'dollar',
    label: 'الدولار والجنيه',
    emoji: '💵',
    query: 'الدولار OR الجنيه',
  ),
  FollowedTopic(
    key: 'weather',
    label: 'الطقس',
    emoji: '🌦️',
    query: 'الطقس OR الأرصاد',
  ),
  FollowedTopic(
    key: 'cinema',
    label: 'سينما وفن',
    emoji: '🎬',
    query: 'سينما OR فيلم OR مسلسل',
  ),
  FollowedTopic(
    key: 'tech',
    label: 'تكنولوجيا',
    emoji: '📱',
    query: 'تكنولوجيا OR ذكاء اصطناعي',
  ),
  FollowedTopic(
    key: 'health',
    label: 'صحتك',
    emoji: '💚',
    query: 'صحة OR وزارة الصحة',
  ),
  FollowedTopic(
    key: 'education',
    label: 'تعليم وامتحانات',
    emoji: '🎓',
    query: 'تعليم OR امتحانات OR الثانوية',
  ),
];

FollowedTopic? presetTopicByKey(String key) {
  for (final topic in presetTopics) {
    if (topic.key == key) return topic;
  }
  return null;
}

/// Builds one combined query from followed preset keys + custom
/// keywords. Returns `null` when the user follows nothing yet.
String? buildInterestsQuery({
  required List<String> followedKeys,
  required List<String> customTopics,
}) {
  final parts = <String>[];
  for (final key in followedKeys) {
    final topic = presetTopicByKey(key);
    if (topic != null) parts.add('(${topic.query})');
  }
  for (final custom in customTopics) {
    final trimmed = custom.trim();
    if (trimmed.isNotEmpty) parts.add('($trimmed)');
  }
  if (parts.isEmpty) return null;
  final query = parts.join(' OR ');
  // NewsAPI caps q at 500 chars; drop trailing topics rather than fail.
  if (query.length <= 480) return query;
  var trimmedQuery = parts.first;
  for (final part in parts.skip(1)) {
    final candidate = '$trimmedQuery OR $part';
    if (candidate.length > 480) break;
    trimmedQuery = candidate;
  }
  return trimmedQuery;
}
