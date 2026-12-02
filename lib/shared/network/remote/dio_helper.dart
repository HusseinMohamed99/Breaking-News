import 'package:breaking_news/shared/models/article.dart';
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
  NewsApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://newsapi.org/',
                receiveDataWhenStatusError: true,
              ),
            );

  final Dio _dio;

  /// Resolved from `--dart-define=NEWS_API_KEY=...`; empty when not provided.
  static const String apiKey = String.fromEnvironment(
    'NEWS_API_KEY',
    defaultValue: '',
  );

  void _requireApiKey() {
    if (apiKey.isEmpty) {
      throw StateError(
        'NEWS_API_KEY is missing. Run the app with '
        '--dart-define=NEWS_API_KEY=<your NewsAPI key>. '
        'Get a free key at https://newsapi.org/register',
      );
    }
  }

  /// Top headlines for one [category] (e.g. `general`, `sports`, `business`).
  Future<List<Article>> getTopHeadlines(String category) async {
    _requireApiKey();
    final response = await _dio.get<dynamic>(
      'v2/top-headlines',
      queryParameters: <String, dynamic>{
        'country': 'us',
        'category': category,
        'apiKey': apiKey,
      },
    );
    return _parseArticles(response.data);
  }

  /// Search all articles matching [query].
  Future<List<Article>> search(String query) async {
    _requireApiKey();
    final response = await _dio.get<dynamic>(
      'v2/everything',
      queryParameters: <String, dynamic>{
        'q': query,
        'apiKey': apiKey,
      },
    );
    return _parseArticles(response.data);
  }

  static List<Article> _parseArticles(dynamic data) {
    final articles = data is Map ? data['articles'] : null;
    if (articles is! List) return <Article>[];
    return articles
        .whereType<Map<String, dynamic>>()
        .map(Article.fromJson)
        .toList();
  }
}
