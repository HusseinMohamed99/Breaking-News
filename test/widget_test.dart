import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Article.fromJson', () {
    test('parses a full article', () {
      final article = Article.fromJson(<String, dynamic>{
        'source': <String, dynamic>{'id': 'bbc-news', 'name': 'BBC News'},
        'author': 'Jane Doe',
        'title': 'Breaking: something happened',
        'description': 'Details here.',
        'url': 'https://example.com/article',
        'urlToImage': 'https://example.com/image.jpg',
        'publishedAt': '2023-07-20T16:57:00Z',
        'content': 'Full content [+123 chars]',
      });

      expect(article.source?.id, 'bbc-news');
      expect(article.source?.name, 'BBC News');
      expect(article.author, 'Jane Doe');
      expect(article.title, 'Breaking: something happened');
      expect(article.description, 'Details here.');
      expect(article.url, 'https://example.com/article');
      expect(article.urlToImage, 'https://example.com/image.jpg');
      expect(article.hasImage, isTrue);
      expect(article.publishedAt, DateTime.utc(2023, 7, 20, 16, 57));
      expect(article.content, 'Full content [+123 chars]');
      expect(article.toJson()['title'], 'Breaking: something happened');
      expect(article.toJson()['publishedAt'], '2023-07-20T16:57:00.000Z');
    });

    test('handles missing and null fields without throwing', () {
      final article = Article.fromJson(<String, dynamic>{
        'source': null,
        'author': null,
        'title': null,
        'description': null,
        'url': null,
        'urlToImage': null,
        'publishedAt': null,
        'content': null,
      });

      expect(article.source, isNull);
      expect(article.author, isNull);
      expect(article.title, isNull);
      expect(article.url, isNull);
      expect(article.urlToImage, isNull);
      expect(article.publishedAt, isNull);
      expect(article.content, isNull);
      expect(article.hasImage, isFalse);
      expect(article.toJson()['source'], isNull);
    });

    test('handles a missing source key, an empty image and an invalid date',
        () {
      final article = Article.fromJson(<String, dynamic>{
        'title': 'Only a title',
        'urlToImage': '',
        'publishedAt': 'not-a-date',
      });

      expect(article.title, 'Only a title');
      expect(article.source, isNull);
      expect(article.publishedAt, isNull);
      expect(article.hasImage, isFalse);
    });
  });

  group('NewsApiClient', () {
    test(
        'throws a StateError naming --dart-define when no key is provided',
        () async {
      final client = NewsApiClient();

      await expectLater(
        client.getTopHeadlines('general'),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('--dart-define=NEWS_API_KEY'),
          ),
        ),
      );
      await expectLater(
        client.search('flutter'),
        throwsA(isA<StateError>()),
      );
    });
  });
}
