import 'package:breaking_news/layout/news_app/news_layout.dart';
import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/modules/onboarding/onboarding_screen.dart';
import 'package:breaking_news/modules/saved/saved_screen.dart';
import 'package:breaking_news/modules/search/search_screen.dart';
import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/l10n/arabic_localizations.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/models/source_info.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:breaking_news/shared/network/remote/news_queries.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_theme.dart';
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
    test('throws a StateError naming --dart-define when no key is provided',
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

  group('Dlwaqti design system & Arabic RTL components', () {
    Widget wrapRtl(Widget child, {ThemeData? theme}) {
      return MaterialApp(
        locale: const Locale('ar'),
        theme: theme ?? DlwaqtiTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      );
    }

    test('DlwaqtiTheme light and dark use exact Dlwaqti color tokens', () {
      expect(DlwaqtiTheme.light.brightness, Brightness.light);
      expect(
        DlwaqtiTheme.light.scaffoldBackgroundColor,
        const Color(0xFFF7F5F0),
      );
      expect(DlwaqtiTheme.light.cardColor, const Color(0xFFFFFFFF));
      expect(
        DlwaqtiTheme.light.colorScheme.onSurface,
        const Color(0xFF14201B),
      );
      expect(
        DlwaqtiTheme.light.colorScheme.primary,
        const Color(0xFF0B6B4F),
      );

      expect(DlwaqtiTheme.dark.brightness, Brightness.dark);
      expect(
        DlwaqtiTheme.dark.scaffoldBackgroundColor,
        const Color(0xFF0C1210),
      );
      expect(DlwaqtiTheme.dark.cardColor, const Color(0xFF16201C));
      expect(
        DlwaqtiTheme.dark.colorScheme.onSurface,
        const Color(0xFFEDF3EF),
      );
      expect(
        DlwaqtiTheme.dark.colorScheme.primary,
        const Color(0xFF2FBF8F),
      );
      expect(DlwaqtiColors.amber, const Color(0xFFF2A93B));
      expect(DlwaqtiColors.breakingRed, const Color(0xFFE5484D));
      expect(
        DlwaqtiColors.light.background,
        isNot(DlwaqtiColors.dark.background),
      );
    });

    test('arabicGreeting returns morning before noon and evening after', () {
      expect(arabicGreeting(DateTime(2026, 12, 7, 9, 30)), 'صباح الخير');
      expect(arabicGreeting(DateTime(2026, 12, 7, 15, 0)), 'مساء الخير');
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

    testWidgets(
        'ErrorState, EmptyState, StoriesRingsRow, BreakingPulseBar, TopNowRail, HeroCard, NewsCard render',
        (tester) async {
      var retried = false;
      const article = Article(
        source: Source(id: 'ahram', name: 'الأهرام'),
        title: 'خبر تجريبي لاختبار التصميم العربي',
        urlToImage: '',
      );
      const railArticles = [
        Article(
          source: Source(id: 's1', name: 'الوطن'),
          title: 'خبر رقم 1',
        ),
        Article(
          source: Source(id: 's2', name: 'المصري اليوم'),
          title: 'خبر رقم 2',
        ),
        Article(
          source: Source(id: 's3', name: 'اليوم السابع'),
          title: 'خبر رقم 3',
        ),
      ];

      await tester.pumpWidget(
        wrapRtl(
          SingleChildScrollView(
            child: Column(
              children: [
                const BreakingPulseBar(article: article),
                StoriesRingsRow(
                  items: [
                    StoryRingItem(
                      id: 'eg',
                      emoji: '🇪🇬',
                      label: 'مصر',
                      isSelected: true,
                      onTap: () {},
                    ),
                    StoryRingItem(
                      id: 'sp',
                      emoji: '⚽',
                      label: 'رياضة',
                      isSelected: false,
                      onTap: () {},
                    ),
                  ],
                ),
                const HeroCard(article: article),
                TopNowRail(articles: railArticles, onSeeAll: () {}),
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

      expect(find.text('عاجل:'), findsOneWidget);
      expect(find.text('أهم خبر'), findsOneWidget);
      expect(find.text('الأبرز الآن 🔥'), findsOneWidget);
      expect(find.text('عرض الكل'), findsOneWidget);
      expect(find.text('لا توجد أخبار حالياً.'), findsOneWidget);
      expect(find.text('حدث خطأ أثناء تحميل الأخبار.'), findsOneWidget);

      await tester.ensureVisible(find.text('إعادة المحاولة'));
      await tester.pump();
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      expect(retried, isTrue);
    });
    testWidgets(
        'ArabicLocalizations sets RTL and provides MaterialLocalizations',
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
          theme: DlwaqtiTheme.light,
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
          theme: DlwaqtiTheme.light,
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

    testWidgets('NewsScreen shows Dlwaqti masthead and Home/Search/Saved tabs',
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
            theme: DlwaqtiTheme.light,
            home: const NewsScreen(),
          ),
        ),
      );

      expect(find.text('أخبار دلوقتي'), findsOneWidget);
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('بحث'), findsWidgets);
      expect(find.text('المحفوظات'), findsOneWidget);
      // Pulse bar is hidden when current section has no articles yet.
      expect(find.byType(BreakingPulseBar), findsNothing);

      await tester.tap(find.text('بحث').last);
      await tester.pump();
      expect(find.text('ابحث عن الأخبار'), findsOneWidget);

      await tester.tap(find.text('المحفوظات'));
      await tester.pump();
      expect(find.byType(SavedScreen), findsOneWidget);
    });
  });

  group('Discovery: sources parsing, section queries, timeAgo & search', () {
    test('NewsApiClient.parseSources parses valid sources and skips invalid',
        () {
      final parsed = NewsApiClient.parseSources(<String, dynamic>{
        'status': 'ok',
        'sources': [
          <String, dynamic>{
            'id': 'argaam',
            'name': 'Argaam',
            'language': 'ar',
            'country': 'sa',
          },
          <String, dynamic>{
            'id': 'sabq',
            'name': 'SABQ',
            'language': 'ar',
          },
          <String, dynamic>{
            'id': '',
            'name': 'Missing Id',
          },
          'not-a-map',
        ],
      });

      expect(parsed.length, 2);
      expect(parsed[0].id, 'argaam');
      expect(parsed[0].name, 'Argaam');
      expect(parsed[0].language, 'ar');
      expect(parsed[1].id, 'sabq');
      expect(NewsApiClient.parseSources(<String, dynamic>{}), isEmpty);
    });

    test('NewsQueries keeps only >=10 Egypt categories and valid query lengths',
        () {
      final labels = NewsQueries.egyptCategories.map((c) => c.label).toList();
      expect(labels, ['الكل', 'رياضة', 'صحة']);

      for (final cat in NewsQueries.egyptCategories) {
        expect(cat.probedTotalResults, greaterThanOrEqualTo(10));
        expect(cat.query.length, lessThan(500));
        expect(cat.query, contains('مصر'));
      }
      expect(NewsQueries.arabWorldQuery.length, lessThan(500));

      final resolvedWorld = NewsQueries.resolveWorldSourceIds(const [
        SourceInfo(id: 'cnn', name: 'CNN'),
        SourceInfo(id: 'bbc-sport', name: 'BBC Sport'),
        SourceInfo(id: 'bbc-news', name: 'BBC News'),
        SourceInfo(id: 'associated-press', name: 'Associated Press'),
        SourceInfo(id: 'al-jazeera-english', name: 'Al Jazeera English'),
      ]);
      expect(
        resolvedWorld,
        ['bbc-news', 'associated-press', 'al-jazeera-english', 'cnn'],
      );
    });

    test('formatArabicTimeAgo handles singular, dual, 3-10, and 11+ forms', () {
      final now = DateTime.utc(2026, 12, 7, 12, 0);
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 11, 50), now: now),
        'منذ 10 دقائق',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 11, 45), now: now),
        'منذ 15 دقيقة',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 11, 0), now: now),
        'منذ ساعة',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 7, 0), now: now),
        'منذ 5 ساعات',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 7, 0, 0), now: now),
        'منذ 12 ساعة',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 6, 12, 0), now: now),
        'منذ يوم',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 12, 2, 12, 0), now: now),
        'منذ 5 أيام',
      );
      expect(
        formatArabicTimeAgo(DateTime.utc(2026, 11, 23, 12, 0), now: now),
        'منذ 14 يوماً',
      );
    });

    test('detectArticleTextDirection matches Arabic vs English headlines', () {
      expect(
          detectArticleTextDirection('خبر عاجل في القاهرة'), TextDirection.rtl);
      expect(
        detectArticleTextDirection('BBC News: Global summit opens'),
        TextDirection.ltr,
      );
      expect(detectArticleTextDirection(''), TextDirection.rtl);
    });

    testWidgets(
        'SearchScreen toggles language and caps/clears recent searches in SharedPreferences',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      final fakeClient = _FakeNewsApiClient();
      final cubit = NewsCubit(apiClient: fakeClient);

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: DlwaqtiTheme.light,
            home: const SearchScreen(),
          ),
        ),
      );

      for (final q in ['ك1', 'ك2', 'ك3', 'ك4', 'ك5', 'ك6']) {
        await cubit.runImmediateSearch(q);
      }
      await tester.pump();

      expect(fakeClient.lastSearchLanguage, 'ar');
      expect(cubit.recentSearches, ['ك6', 'ك5', 'ك4', 'ك3', 'ك2']);
      expect(
        CacheHelper.getStringList(key: NewsCubit.recentSearchesKey),
        ['ك6', 'ك5', 'ك4', 'ك3', 'ك2'],
      );

      await tester.tap(find.text('كل اللغات'));
      await tester.pump();
      expect(cubit.searchArabicOnly, isFalse);

      await cubit.runImmediateSearch('Cairo');
      expect(fakeClient.lastSearchLanguage, isNull);

      await tester.enterText(find.byType(TextFormField), '');
      await tester.pump();
      expect(find.text('عمليات البحث الأخيرة'), findsOneWidget);
      expect(find.text('مسح الكل'), findsOneWidget);

      await tester.tap(find.text('مسح الكل'));
      await tester.pump();
      expect(cubit.recentSearches, isEmpty);
      expect(find.text('ابحث في الأخبار العربية والعالمية.'), findsOneWidget);
    });

    testWidgets(
        'HomeDiscoveryScreen switches Egypt / Arab World / World and filters by source',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      final fakeClient = _FakeNewsApiClient();
      final cubit = NewsCubit(apiClient: fakeClient)..loadEgyptFeed();

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: DlwaqtiTheme.light,
            home: const NewsScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(StoriesRingsRow), findsOneWidget);
      expect(find.byType(BreakingPulseBar), findsOneWidget);
      expect(find.text('مصر'), findsOneWidget);
      expect(find.text('العالم العربي'), findsOneWidget);
      expect(find.text('العالم'), findsOneWidget);
      expect(find.text('خبر مصري'), findsWidgets);

      await tester.tap(find.text('العالم العربي'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Argaam'), findsOneWidget);
      expect(find.text('خبر عربي'), findsWidgets);

      await tester.tap(find.text('Argaam'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(fakeClient.lastSourceFilter, ['argaam']);
      expect(find.text('خبر من أرقام'), findsWidgets);

      await tester.tap(find.text('العالم'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('World breaking headline'), findsWidgets);
    });
  });

  group('Article detail, bookmarks persistence, and share', () {
    test(
        'Bookmarks persist as JSON in SharedPreferences and round-trip cleanly',
        () async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();

      final cubit1 = NewsCubit(apiClient: _FakeNewsApiClient());
      final article = Article(
        source: const Source(id: 'ahram', name: 'الأهرام'),
        author: 'محرر الأخبار',
        title: 'خبر محفوظ للاختبار',
        description: 'تفاصيل الخبر التجريبي.',
        url: 'https://example.com/egypt/1',
        urlToImage: 'https://example.com/image.jpg',
        publishedAt: DateTime.utc(2026, 12, 7, 10, 30),
        content: 'محتوى الخبر [+120 chars]',
      );

      expect(cubit1.isSaved(article), isFalse);
      await cubit1.toggleBookmark(article);
      expect(cubit1.isSaved(article), isTrue);
      expect(
        CacheHelper.getString(key: NewsCubit.savedArticlesKey),
        contains('https://example.com/egypt/1'),
      );

      // Recreate cubit to verify reload from SharedPreferences JSON.
      final cubit2 = NewsCubit(apiClient: _FakeNewsApiClient());
      expect(cubit2.savedArticles.length, 1);
      expect(cubit2.savedArticles.first.title, 'خبر محفوظ للاختبار');
      expect(cubit2.savedArticles.first.source?.name, 'الأهرام');
      expect(
        cubit2.savedArticles.first.publishedAt,
        DateTime.utc(2026, 12, 7, 10, 30),
      );
      expect(cubit2.isSaved(article), isTrue);

      await cubit2.removeBookmark(article);
      expect(cubit2.savedArticles, isEmpty);
      expect(cubit2.isSaved(article), isFalse);
    });

    test('Arabic vs English title direction detection matches U+0600-U+06FF',
        () {
      expect(
        detectArticleTextDirection('القاهرة تستضيف قمة اقتصادية'),
        TextDirection.rtl,
      );
      expect(
        detectArticleTextDirection('BBC News reports major summit in Cairo'),
        TextDirection.ltr,
      );
      expect(
        detectArticleTextDirection('2026: Egypt (مصر) economy update'),
        TextDirection.rtl,
      );
    });

    testWidgets(
        'ArticleDetailScreen renders Arabic RTL and English LTR inside Arabic shell, shares and bookmarks',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      final cubit = NewsCubit(apiClient: _FakeNewsApiClient());
      String? sharedPayload;

      final arabicArticle = Article(
        source: const Source(id: 'eg', name: 'الأهرام'),
        title: 'أخبار مصر: افتتاح مشروع جديد',
        description: 'وصف تفصيلي للخبر المصري.',
        content: 'المحتوى الكامل للخبر المصري [+450 chars]',
        url: 'https://example.com/ar',
        publishedAt: DateTime.utc(2026, 12, 7, 11, 0),
      );

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: DlwaqtiTheme.light,
            home: ArticleDetailScreen(
              article: arabicArticle,
              sectionLabel: 'مصر',
              onShare: (text) async => sharedPayload = text,
            ),
          ),
        ),
      );

      expect(find.text('مصر'), findsOneWidget);
      expect(find.text('الخلاصة في سطرين'), findsOneWidget);
      expect(find.text('وصف تفصيلي للخبر المصري.'), findsOneWidget);
      expect(find.text('قراءة المقال كاملاً'), findsOneWidget);
      expect(find.text('المحتوى الكامل للخبر المصري'), findsOneWidget);
      expect(find.textContaining('[+450 chars]'), findsNothing);

      final arHeadlineDir = tester
          .widget<Directionality>(
            find
                .ancestor(
                  of: find.text('أخبار مصر: افتتاح مشروع جديد'),
                  matching: find.byType(Directionality),
                )
                .first,
          )
          .textDirection;
      expect(arHeadlineDir, TextDirection.rtl);

      await tester.ensureVisible(find.text('مشاركة'));
      await tester.pump();
      await tester.tap(find.text('مشاركة'));
      await tester.pump();
      expect(
        sharedPayload,
        'أخبار مصر: افتتاح مشروع جديد\nhttps://example.com/ar',
      );

      await tester.ensureVisible(find.text('حفظ'));
      await tester.pump();
      await tester.tap(find.text('حفظ'));
      await tester.pump();
      expect(cubit.isSaved(arabicArticle), isTrue);

      final englishArticle = Article(
        source: const Source(id: 'bbc-news', name: 'BBC News'),
        title: 'Global markets rally after rate decision',
        description: '',
        url: 'https://example.com/en',
        publishedAt: DateTime.utc(2026, 12, 7, 11, 0),
      );

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: DlwaqtiTheme.light,
            home: ArticleDetailScreen(
              article: englishArticle,
              sectionLabel: 'العالم',
            ),
          ),
        ),
      );

      final enHeadlineDir = tester
          .widget<Directionality>(
            find
                .ancestor(
                  of: find.text('Global markets rally after rate decision'),
                  matching: find.byType(Directionality),
                )
                .first,
          )
          .textDirection;
      expect(enHeadlineDir, TextDirection.ltr);
      // Summary box is hidden when description is empty.
      expect(find.text('الخلاصة في سطرين'), findsNothing);
      expect(find.text('قراءة المقال كاملاً'), findsOneWidget);
    });

    testWidgets(
        'Tapping NewsCard opens ArticleDetailScreen and SavedScreen lists/removes bookmarks',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      final cubit = NewsCubit(apiClient: _FakeNewsApiClient())..loadEgyptFeed();

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: ArabicLocalizations.delegates,
            theme: DlwaqtiTheme.light,
            home: const NewsScreen(),
          ),
        ),
      );
      await tester.pump();

      // Scroll down so SliverList builds NewsCard, then bookmark from NewsCard.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -550));
      await tester.pump();
      await tester.tap(
        find
            .descendant(
              of: find.byType(NewsCard).first,
              matching: find.byIcon(Icons.bookmark_border_rounded),
            )
            .first,
      );
      await tester.pump();
      expect(cubit.savedArticles.length, 1);

      // Navigate to Saved tab and open detail on tap.
      await tester.tap(find.text('المحفوظات'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('المقالات المحفوظة'), findsOneWidget);
      expect(find.byType(NewsCard), findsOneWidget);

      await tester.tap(find.byType(NewsCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ArticleDetailScreen), findsOneWidget);

      // Unbookmark from detail screen, pop back to SavedScreen empty state.
      await tester.ensureVisible(find.text('محفوظ'));
      await tester.pump();
      await tester.tap(find.text('محفوظ'));
      await tester.pump();
      await tester.ensureVisible(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'لا توجد مقالات محفوظة بعد.\nستظهر هنا الأخبار التي تحفظها لقراءتها لاحقاً.',
        ),
        findsOneWidget,
      );
    });
  });
}

class _FakeNewsApiClient extends NewsApiClient {
  String? lastSearchLanguage;
  List<String>? lastSourceFilter;

  @override
  Future<List<Article>> getEverything({
    required String query,
    String? language = 'ar',
    String sortBy = 'publishedAt',
    int page = 1,
    int pageSize = 20,
  }) async {
    lastSearchLanguage = language;
    if (query.startsWith('السعودية')) {
      return const [
        Article(
          source: Source(id: 'arab', name: 'العربية'),
          title: 'خبر عربي',
        ),
      ];
    }
    if (query.startsWith('مصر')) {
      return const [
        Article(
          source: Source(id: 'eg', name: 'الأهرام'),
          title: 'خبر مصري',
        ),
      ];
    }
    return [
      Article(
        source: const Source(id: 'search', name: 'بحث'),
        title: 'نتيجة: $query',
      ),
    ];
  }

  @override
  Future<List<SourceInfo>> getSources({required String language}) async {
    if (language == 'ar') {
      return const [
        SourceInfo(id: 'argaam', name: 'Argaam', language: 'ar'),
        SourceInfo(id: 'sabq', name: 'SABQ', language: 'ar'),
      ];
    }
    return const [
      SourceInfo(id: 'bbc-news', name: 'BBC News', language: 'en'),
      SourceInfo(
        id: 'associated-press',
        name: 'Associated Press',
        language: 'en',
      ),
    ];
  }

  @override
  Future<List<Article>> getTopHeadlinesBySources(
    List<String> sourceIds,
  ) async {
    lastSourceFilter = sourceIds;
    if (sourceIds.contains('argaam')) {
      return const [
        Article(
          source: Source(id: 'argaam', name: 'Argaam'),
          title: 'خبر من أرقام',
        ),
      ];
    }
    return const [
      Article(
        source: Source(id: 'bbc-news', name: 'BBC News'),
        title: 'World breaking headline',
      ),
    ];
  }
}
