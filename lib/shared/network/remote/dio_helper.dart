import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/models/source_info.dart';
import 'package:dio/dio.dart';

/// NewsAPI.org client.
///
/// The API key is **never** stored in source code. Pass it at build/run time:
///
/// ```sh
/// flutter run --dart-define=NEWS_API_KEY=<your key>
/// ```
///
/// Get a free key at https://newsapi.org/register — and revoke the old key
/// that used to be hardcoded in the source, it was public.
class NewsApiClient {
  NewsApiClient({Dio? dio, String? apiKeyOverride})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://newsapi.org/',
                receiveDataWhenStatusError: true,
              ),
            ),
        _apiKeyOverride = apiKeyOverride;

  final Dio _dio;
  final String? _apiKeyOverride;

  /// Resolved from `--dart-define=NEWS_API_KEY=...`; empty when not provided.
  static const String apiKey = String.fromEnvironment(
    'NEWS_API_KEY',
    defaultValue: '',
  );

  String get _effectiveApiKey => _apiKeyOverride ?? apiKey;

  void _requireApiKey() {
    if (_effectiveApiKey.isEmpty) {
      throw StateError(
        'NEWS_API_KEY is missing. Run the app with '
        '--dart-define=NEWS_API_KEY=<your NewsAPI key>. '
        'Get a free key at https://newsapi.org/register',
      );
    }
  }

  /// Legacy category headlines helper kept for compatibility with existing
  /// category screens.
  Future<List<Article>> getTopHeadlines(String category) async {
    _requireApiKey();
    final response = await _dio.get<dynamic>(
      'v2/top-headlines',
      queryParameters: <String, dynamic>{
        'country': 'us',
        'category': category,
        'apiKey': _effectiveApiKey,
      },
    );
    return parseArticles(response.data);
  }

  /// Fetches `v2/everything` articles for [query], optionally filtered by
  /// [language] (`'ar'` by default, or `null` for all languages).
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    _requireApiKey();
    final params = <String, dynamic>{
      'q': query,
      'sortBy': sortBy,
      'page': page,
      'pageSize': pageSize,
      'apiKey': _effectiveApiKey,
    };
    if (language != null && language.isNotEmpty) {
      params['language'] = language;
    }
    final response = await _dio.get<dynamic>(
      'v2/everything',
      queryParameters: params,
    );
    return parseArticles(response.data);
  }

  /// Fetches available outlets from `v2/top-headlines/sources` for [language].
  Future<List<SourceInfo>> getSources({required String language}) async {
    _requireApiKey();
    final response = await _dio.get<dynamic>(
      'v2/top-headlines/sources',
      queryParameters: <String, dynamic>{
        'language': language,
        'apiKey': _effectiveApiKey,
      },
    );
    return parseSources(response.data);
  }

  /// Fetches `v2/top-headlines` for one or more NewsAPI source IDs (never mixed
  /// with `country` or `category`).
  Future<List<Article>> getTopHeadlinesBySources(
    List<String> sourceIds,
  ) async {
    _requireApiKey();
    final joined =
        sourceIds.map((id) => id.trim()).where((id) => id.isNotEmpty).join(',');
    if (joined.isEmpty) return <Article>[];
    final response = await _dio.get<dynamic>(
      'v2/top-headlines',
      queryParameters: <String, dynamic>{
        'sources': joined,
        'apiKey': _effectiveApiKey,
      },
    );
    return parseArticles(response.data);
  }

  /// Searches articles matching [query] via `v2/everything`.
  Future<List<Article>> search(
    String query, {
    String? language = 'ar',
    String sortBy = 'publishedAt',
  }) async {
    return getEverything(
      query: query,
      language: language,
      sortBy: sortBy,
    );
  }

  static List<Article> parseArticles(dynamic data) {
    final articles = data is Map ? data['articles'] : null;
    if (articles is! List) return <Article>[];
    return articles
        .whereType<Map<String, dynamic>>()
        .map(Article.fromJson)
        .toList();
  }

  static List<SourceInfo> parseSources(dynamic data) {
    final sources = data is Map ? data['sources'] : null;
    if (sources is! List) return <SourceInfo>[];
    return sources
        .whereType<Map<String, dynamic>>()
        .map(SourceInfo.fromJson)
        .where((source) => source.id.isNotEmpty && source.name.isNotEmpty)
        .toList();
  }
}
