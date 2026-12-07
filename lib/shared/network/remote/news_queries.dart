import 'package:breaking_news/shared/models/source_info.dart';

/// Home discovery sections for the Egyptian Arabic-first news experience.
enum NewsSection {
  egypt('مصر'),
  arabWorld('العالم العربي'),
  world('العالم');

  const NewsSection(this.label);

  final String label;
}

/// Verified Egypt category query backed by `v2/everything?language=ar`.
class EgyptCategoryFilter {
  const EgyptCategoryFilter({
    required this.key,
    required this.label,
    required this.query,
    required this.probedTotalResults,
  });

  final String key;
  final String label;
  final String query;
  final int probedTotalResults;
}

/// Live-probed queries and source allowlists for NewsAPI.org endpoints.
///
/// Only Egypt categories whose live probe count met the `>= 10` threshold
/// are exposed in [egyptCategories]. Dropped categories (`business`: 3,
/// `technology`: 1, `science`: 5, `entertainment`: 2) are preserved in
/// [probedEgyptCategories] for testability and auditability.
class NewsQueries {
  const NewsQueries._();

  static const int minCategoryProbeCount = 10;

  static const List<EgyptCategoryFilter> probedEgyptCategories = [
    EgyptCategoryFilter(
      key: 'all',
      label: 'الكل',
      query: 'مصر',
      probedTotalResults: 188,
    ),
    EgyptCategoryFilter(
      key: 'sports',
      label: 'رياضة',
      query: 'مصر AND (رياضة OR كرة القدم OR الأهلي OR الزمالك OR الدوري)',
      probedTotalResults: 19,
    ),
    EgyptCategoryFilter(
      key: 'business',
      label: 'اقتصاد',
      query: 'مصر AND (اقتصاد OR البورصة OR الجنيه OR استثمار OR أسعار)',
      probedTotalResults: 3,
    ),
    EgyptCategoryFilter(
      key: 'technology',
      label: 'تكنولوجيا',
      query: 'مصر AND (تكنولوجيا OR اتصالات OR إنترنت)',
      probedTotalResults: 1,
    ),
    EgyptCategoryFilter(
      key: 'health',
      label: 'صحة',
      query: 'مصر AND (صحة OR وزارة الصحة OR مستشفى)',
      probedTotalResults: 25,
    ),
    EgyptCategoryFilter(
      key: 'science',
      label: 'علوم',
      query: 'مصر AND (علوم OR بحث علمي OR جامعة)',
      probedTotalResults: 5,
    ),
    EgyptCategoryFilter(
      key: 'entertainment',
      label: 'ترفيه',
      query: 'مصر AND (فن OR سينما OR مسلسل OR أغنية)',
      probedTotalResults: 2,
    ),
  ];

  /// Active Egypt category chips meeting the >= 10 probe threshold:
  /// All (`الكل`, 188), Sports (`رياضة`, 19), Health (`صحة`, 25).
  static final List<EgyptCategoryFilter> egyptCategories = probedEgyptCategories
      .where((c) => c.probedTotalResults >= minCategoryProbeCount)
      .toList(growable: false);

  /// Arab World `v2/everything` query (143 chars, under NewsAPI's 500-char cap).
  static const String arabWorldQuery =
      'السعودية OR الإمارات OR قطر OR الكويت OR الأردن OR المغرب OR العراق '
      'OR سوريا OR لبنان OR ليبيا OR السودان OR اليمن OR عمان OR البحرين '
      'OR فلسطين';

  /// Preferred World English outlets checked against `sources?language=en`.
  static const List<String> preferredWorldSourceIds = [
    'bbc-news',
    'associated-press',
    'al-jazeera-english',
    'cnn',
    'the-guardian',
    'sky-news',
  ];

  /// Filters live `sources?language=en` entries to the requested major outlets,
  /// preserving [preferredWorldSourceIds] order and ignoring absent outlets.
  static List<String> resolveWorldSourceIds(List<SourceInfo> enSources) {
    final available = enSources
        .map((s) => s.id)
        .where((id) => id.isNotEmpty)
        .toSet();
    return preferredWorldSourceIds
        .where(available.contains)
        .toList(growable: false);
  }
}
