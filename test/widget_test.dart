import 'package:breaking_news/layout/news_app/news_layout.dart';
import 'package:breaking_news/modules/onboarding/onboarding_screen.dart';
import 'package:breaking_news/modules/saved/saved_screen.dart';
import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/l10n/arabic_localizations.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('Press design system & Arabic RTL components', () {
    Widget wrapRtl(Widget child, {ThemeData? theme}) {
      return MaterialApp(
        locale: const Locale('ar'),
        theme: theme ?? PressTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      );
    }

    test('PressTheme light and dark use distinct Press color tokens', () {
      expect(PressTheme.light.brightness, Brightness.light);
      expect(PressTheme.light.scaffoldBackgroundColor, const Color(0xFFFAF8F3));
      expect(PressTheme.light.colorScheme.onSurface, const Color(0xFF16130E));
      expect(PressTheme.light.colorScheme.primary, const Color(0xFFC8102E));

      expect(PressTheme.dark.brightness, Brightness.dark);
      expect(PressTheme.dark.scaffoldBackgroundColor, const Color(0xFF101014));
      expect(PressTheme.dark.colorScheme.surface, const Color(0xFF1A1A20));
      expect(PressTheme.dark.colorScheme.onSurface, const Color(0xFFF2EFE9));
      expect(PressTheme.dark.colorScheme.primary, const Color(0xFFE5484D));
      expect(PressColors.light.background, isNot(PressColors.dark.background));
    });

    test('formatArabicTimeAgo formats relative Arabic timestamps', () {
      final now = DateTime.utc(2026, 12, 7, 12, 0);
      expect(formatArabicTimeAgo(null, now: now), '');
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 12, 0), now: now),
        'الآن',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 11, 59), now: now),
        'منذ دقيقة',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 11, 55), now: now),
        'منذ 5 دقائق',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 10, 0), now: now),
        'منذ ساعتين',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 5, 12, 0), now: now),
        'منذ يومين',
      );
    });

    testWidgets('ArticleImage shows placeholder for null or empty URLs',
        (tester) async {
      await tester.pumpWidget(
        wrapRtl(
          const Column(
            children: [
              ArticleImage(imageUrl: null, width: 100, height: 80),
              ArticleImage(imageUrl: '   ', width: 100, height: 80),
            ],
          ),
        ),
      );

      expect(find.byType(ArticleImagePlaceholder), findsNWidgets(2));
      expect(find.byType(CachedNetworkImage), findsNothing);
    });

    testWidgets('ErrorState, EmptyState, CategoryChip, HeroCard, NewsCard render',
        (tester) async {
      var retried = false;
      const article = Article(
        source: Source(id: 'ahram', name: 'الأهرام'),
        title: 'خبر تجريبي لاختبار التصميم العربي',
        urlToImage: '',
      );

      await tester.pumpWidget(
        wrapRtl(
          SingleChildScrollView(
            child: Column(
              children: [
                const SectionHeader(title: 'أبرز الأخبار'),
                Row(
                  children: [
                    CategoryChip(
                      label: 'عام',
                      isSelected: true,
                      onTap: () {},
                    ),
                    CategoryChip(
                      label: 'رياضة',
                      isSelected: false,
                      onTap: () {},
                    ),
                  ],
                ),
                const HeroCard(article: article),
                const NewsCard(article: article),
                const EmptyState(),
                ErrorState(
                  details: 'خطأ في الشبكة',
                  onRetry: () => retried = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('أبرز الأخبار'), findsOneWidget);
      expect(find.text('عاجل'), findsOneWidget);
      expect(find.text('لا توجد أخبار حالياً.'), findsOneWidget);
      expect(find.text('حدث خطأ أثناء تحميل الأخبار.'), findsOneWidget);

      await tester.ensureVisible(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      expect(retried, isTrue);
    });
    testWidgets('ArabicLocalizations sets RTL and provides MaterialLocalizations',
        (tester) async {
      TextDirection? resolvedDirection;
      MaterialLocalizations? materialLoc;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: ArabicLocalizations.delegates,
          home: Builder(
            builder: (context) {
              resolvedDirection = Directionality.of(context);
              materialLoc = MaterialLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(resolvedDirection, TextDirection.rtl);
      expect(materialLoc, isNotNull);
    });
  });

  group('Onboarding & 3-tab Arabic navigation shell', () {
    testWidgets(
        'OnboardingScreen renders 3 Arabic pages and saves onboarding_done on completion',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      var finished = false;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: ArabicLocalizations.delegates,
          theme: PressTheme.light,
          home: OnboardingScreen(
            onFinished: () => finished = true,
          ),
        ),
      );

      expect(find.text('أخبار مصر أولاً'), findsOneWidget);
      expect(find.text('تخطي'), findsOneWidget);
      expect(find.text('التالي'), findsOneWidget);

      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('العالم العربي وما بعده'), findsOneWidget);

      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('احفظ وشارك'), findsOneWidget);
      expect(find.text('ابدأ الآن'), findsOneWidget);

      await tester.tap(find.text('ابدأ الآن'));
      await tester.pumpAndSettle();
      expect(finished, isTrue);
      expect(CacheHelper.getBoolean(key: onboardingDoneKey), isTrue);
    });

    testWidgets('OnboardingScreen Skip button persists onboarding_done',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      var finished = false;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: ArabicLocalizations.delegates,
          theme: PressTheme.light,
          home: OnboardingScreen(
            onFinished: () => finished = true,
          ),
        ),
      );

      await tester.tap(find.text('تخطي'));
      await tester.pumpAndSettle();
      expect(finished, isTrue);
      expect(CacheHelper.getBoolean(key: onboardingDoneKey), isTrue);
    });

    testWidgets('NewsScreen shows Press masthead and Home/Search/Saved tabs',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => NewsCubit(),
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: PressTheme.light,
            home: const NewsScreen(),
          ),
        ),
      );

      expect(find.text('أخبار عاجلة'), findsOneWidget);
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('بحث'), findsOneWidget);
      expect(find.text('المحفوظات'), findsOneWidget);

      await tester.tap(find.text('بحث'));
      await tester.pump();
      expect(find.text('ابحث عن الأخبار'), findsOneWidget);

      await tester.tap(find.text('المحفوظات'));
      await tester.pump();
      expect(find.byType(SavedScreen), findsOneWidget);
    });
  });
}
