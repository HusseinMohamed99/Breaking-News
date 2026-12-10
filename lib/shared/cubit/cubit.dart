import 'dart:async';
import 'dart:convert';

import 'package:breaking_news/core/preferences/app_theme_preference.dart';
import 'package:breaking_news/core/preferences/followed_topics.dart';
import 'package:breaking_news/core/services/notifications/notification_models.dart';
import 'package:breaking_news/core/services/cache/feed_cache.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/core/utils/article_feed_quality.dart';
import 'package:breaking_news/core/utils/article_sorting.dart';
import 'package:breaking_news/modules/business/business_screen.dart';
import 'package:breaking_news/modules/entertainment/entertainment_screen.dart';
import 'package:breaking_news/modules/general/general_screen.dart';
import 'package:breaking_news/modules/health/health_screen.dart';
import 'package:breaking_news/modules/science/science_screen.dart';
import 'package:breaking_news/modules/sports/sports_screen.dart';
import 'package:breaking_news/modules/technology/technology_screen.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/models/source_info.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:breaking_news/shared/network/remote/news_queries.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewsCubit extends Cubit<NewsStates> {
  NewsCubit({
    NewsApiClient? apiClient,
    NotificationService? notificationService,
  })  : _apiClient = apiClient ?? NewsApiClient(),
        _notificationService =
            notificationService ?? LocalNotificationService(),
        recentSearches = CacheHelper.getStringList(key: recentSearchesKey),
        savedArticles = decodeSavedArticles(
          CacheHelper.getString(key: savedArticlesKey),
        ),
        notificationPreferences = NotificationPreferences.decode(
          CacheHelper.getString(key: notificationPreferencesKey),
        ),
        notificationInbox = NotificationInboxItem.decodeList(
          CacheHelper.getString(key: notificationInboxKey),
        ),
        readingHistory = decodeReadingHistory(
          CacheHelper.getString(key: readingHistoryKey),
        ),
        articleFontScale = ArticleFontScale.normalize(
          (CacheHelper.getData(key: articleFontScaleKey) as num?)?.toDouble(),
        ),
        followedTopicKeys = CacheHelper.getStringList(key: followedTopicsKey),
        customTopics = CacheHelper.getStringList(key: customTopicsKey),
        themePreference = AppThemePreference.decode(
          CacheHelper.getString(key: themePreferenceKey),
          legacyIsDark: CacheHelper.getBoolean(key: 'isDark'),
        ),
        super(NewsInitialState()) {
    unawaited(_notificationService.initialize());
  }

  static NewsCubit get(BuildContext context) => BlocProvider.of(context);

  static const String recentSearchesKey = 'recent_searches';
  static const String savedArticlesKey = 'saved_articles';
  static const String notificationPreferencesKey = 'notification_prefs';
  static const String notificationInboxKey = 'notification_inbox';
  static const int maxRecentSearches = 5;
  static const int maxNotificationInboxItems = 50;
  static const String readingHistoryKey = 'reading_history';
  static const String articleFontScaleKey = 'article_font_scale';
  static const String themePreferenceKey = 'theme_mode';
  static const String followedTopicsKey = 'followed_topics';
  static const String customTopicsKey = 'custom_topics';
  static const int maxReadingHistoryEntries = 50;
  static const int maxCachedFeedArticles = 30;

  final NewsApiClient _apiClient;
  final NotificationService _notificationService;

  int currentIndex = 0;
  int selectedCategoryIndex = 0;
  NewsSection currentSection = NewsSection.egypt;
  int selectedEgyptCategoryIndex = 0;

  List<String> title = [
    'عام',
    'رياضة',
    'اقتصاد',
    'علوم',
    'تكنولوجيا',
    'صحة',
    'ترفيه',
  ];

  List<BottomNavigationBarItem> bottomItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home_rounded),
      label: 'الرئيسية',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.search_rounded),
      label: 'بحث',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.bookmark_border_rounded),
      activeIcon: Icon(Icons.bookmark_rounded),
      label: 'المحفوظات',
    ),
  ];

  List<Widget> screens = [
    const GeneralScreen(),
    const SportsScreen(),
    const BusinessScreen(),
    const ScienceScreen(),
    const TechnologyScreen(),
    const HealthScreen(),
    const EntertainmentScreen(),
  ];

  void changeBottomNavBar(int index) {
    currentIndex = index;
    emit(NewsBottomNavState());
  }

  void selectCategory(int index) {
    selectedCategoryIndex = index;
    if (index == 1) getSports();
    if (index == 2) getBusiness();
    if (index == 3) getScience();
    if (index == 4) getTechnology();
    if (index == 5) getHealth();
    if (index == 6) getEntertainment();

    emit(NewsCategoryChangeState());
  }

  // --- Discovery sections (Egypt / Arab World / World) ---

  final Map<String, List<Article>> _egyptFeeds = <String, List<Article>>{};
  bool isEgyptLoading = false;
  String? egyptError;

  /// Pagination for the `everything`-backed feeds (Egypt + Arab World).
  /// A full page back means there may be more; a short page ends it.
  static const int feedPageSize = 20;
  final Map<String, int> _egyptPages = <String, int>{};
  final Set<String> _egyptHasMore = <String>{};
  bool isEgyptLoadingMore = false;
  int _arabWorldPage = 1;
  bool arabWorldHasMore = false;
  bool isArabWorldLoadingMore = false;

  bool get egyptHasMore => _egyptHasMore.contains(activeEgyptCategory.key);

  bool get activeFeedHasMore => switch (currentSection) {
        NewsSection.egypt => egyptHasMore,
        NewsSection.arabWorld =>
          selectedArabSourceId == null && arabWorldHasMore,
        NewsSection.world => false,
      };

  bool get activeFeedLoadingMore => switch (currentSection) {
        NewsSection.egypt => isEgyptLoadingMore,
        NewsSection.arabWorld => isArabWorldLoadingMore,
        NewsSection.world => false,
      };

  /// Every article currently loaded anywhere, for related-article picks.
  List<Article> get relatedPool => <Article>[
        ...egyptArticles,
        ...activeArabArticles,
        ...worldArticles,
        ...savedArticles,
        ...readingHistory.map((entry) => entry.article),
      ];

  EgyptCategoryFilter get activeEgyptCategory =>
      NewsQueries.egyptCategories[selectedEgyptCategoryIndex];

  List<Article> get egyptArticles =>
      _egyptFeeds[activeEgyptCategory.key] ?? const <Article>[];

  List<SourceInfo> arabSources = <SourceInfo>[];
  String? selectedArabSourceId;
  List<Article> _arabWorldArticles = <Article>[];
  final Map<String, List<Article>> _arabSourceFeeds = <String, List<Article>>{};
  bool isArabWorldLoading = false;
  String? arabWorldError;

  List<Article> get activeArabArticles => selectedArabSourceId == null
      ? _arabWorldArticles
      : (_arabSourceFeeds[selectedArabSourceId!] ?? const <Article>[]);

  List<String> worldSourceIds = <String>[];
  List<Article> worldArticles = <Article>[];
  bool isWorldLoading = false;
  String? worldError;

  /// When each feed snapshot was fetched, keyed by [FeedCacheKeys] value.
  final Map<String, DateTime> feedUpdatedAt = <String, DateTime>{};

  /// Feed keys currently showing a disk snapshot because the live fetch
  /// has not succeeded yet (offline / error with cached content).
  final Set<String> feedsFromCache = <String>{};

  String get _activeFeedCacheKey {
    switch (currentSection) {
      case NewsSection.egypt:
        return FeedCacheKeys.egypt(activeEgyptCategory.key);
      case NewsSection.arabWorld:
        return selectedArabSourceId == null
            ? FeedCacheKeys.arabWorld
            : FeedCacheKeys.arabSource(selectedArabSourceId!);
      case NewsSection.world:
        return FeedCacheKeys.world;
    }
  }

  bool get activeFeedFromCache => feedsFromCache.contains(_activeFeedCacheKey);

  DateTime? get activeFeedUpdatedAt => feedUpdatedAt[_activeFeedCacheKey];

  CachedFeed? _readCachedFeed(String key) {
    final cached = CachedFeed.decode(CacheHelper.getString(key: key));
    if (cached != null) {
      feedUpdatedAt[key] = cached.savedAt;
    }
    return cached;
  }

  Future<void> _persistFeed(String key, List<Article> articles) async {
    final snapshot = CachedFeed(
      articles: articles.take(maxCachedFeedArticles).toList(),
      savedAt: DateTime.now(),
    );
    feedUpdatedAt[key] = snapshot.savedAt;
    feedsFromCache.remove(key);
    await CacheHelper.putString(key: key, value: snapshot.encode());
  }

  void selectSection(NewsSection section) {
    if (currentSection == section) return;
    currentSection = section;
    emit(NewsSectionChangeState());

    switch (section) {
      case NewsSection.egypt:
        unawaited(loadEgyptFeed());
      case NewsSection.arabWorld:
        unawaited(loadArabSources());
        unawaited(loadArabWorldFeed());
      case NewsSection.world:
        unawaited(loadWorldFeed());
    }
  }

  Future<void> refreshCurrentSection() {
    switch (currentSection) {
      case NewsSection.egypt:
        return loadEgyptFeed(forceRefresh: true);
      case NewsSection.arabWorld:
        unawaited(loadArabSources(forceRefresh: true));
        return loadArabWorldFeed(forceRefresh: true);
      case NewsSection.world:
        return loadWorldFeed(forceRefresh: true);
    }
  }

  void selectEgyptCategory(int index) {
    if (index < 0 || index >= NewsQueries.egyptCategories.length) return;
    selectedEgyptCategoryIndex = index;
    egyptError = null;
    emit(NewsCategoryChangeState());
    unawaited(loadEgyptFeed());
  }

  Future<void> loadEgyptFeed({bool forceRefresh = false}) async {
    final category = activeEgyptCategory;
    final cached = _egyptFeeds[category.key];
    if (!forceRefresh && cached != null) {
      egyptError = null;
      emit(NewsEgyptSuccessState());
      return;
    }

    final cacheKey = FeedCacheKeys.egypt(category.key);
    if (cached == null) {
      final snapshot = _readCachedFeed(cacheKey);
      if (snapshot != null) {
        _egyptFeeds[category.key] = snapshot.articles;
        feedsFromCache.add(cacheKey);
      }
    }

    isEgyptLoading = true;
    egyptError = null;
    emit(NewsEgyptLoadingState());

    try {
      final fetched = await _apiClient.getEverything(
        query: category.query,
        language: 'ar',
        sortBy: 'publishedAt',
        pageSize: feedPageSize,
      );
      if (isClosed) return;
      final articles = dedupeArticles(fetched);
      _egyptFeeds[category.key] = articles;
      _egyptPages[category.key] = 1;
      if (fetched.length >= feedPageSize) {
        _egyptHasMore.add(category.key);
      } else {
        _egyptHasMore.remove(category.key);
      }
      isEgyptLoading = false;
      egyptError = null;
      emit(NewsEgyptSuccessState());
      unawaited(_persistFeed(cacheKey, articles));
      unawaited(_checkHeadlinesForNotifications(category.key, articles));
    } catch (error) {
      if (isClosed) return;
      isEgyptLoading = false;
      if (egyptArticles.isNotEmpty) {
        // Offline with a real snapshot: keep showing it, honestly labeled.
        feedsFromCache.add(cacheKey);
        egyptError = null;
        emit(NewsEgyptSuccessState());
      } else {
        egyptError = error.toString();
        emit(NewsEgyptErrorState(error.toString()));
      }
    }
  }

  /// Appends the next Egypt page for the active category. Failures keep
  /// the current list and simply stop offering more.
  Future<void> loadMoreEgypt() async {
    final category = activeEgyptCategory;
    if (isEgyptLoadingMore || !egyptHasMore) return;
    isEgyptLoadingMore = true;
    emit(NewsEgyptLoadingState());
    try {
      final nextPage = (_egyptPages[category.key] ?? 1) + 1;
      final fetched = await _apiClient.getEverything(
        query: category.query,
        language: 'ar',
        sortBy: 'publishedAt',
        page: nextPage,
        pageSize: feedPageSize,
      );
      if (isClosed) return;
      _egyptPages[category.key] = nextPage;
      if (fetched.length < feedPageSize) {
        _egyptHasMore.remove(category.key);
      }
      _egyptFeeds[category.key] = dedupeArticles(
        <Article>[...?_egyptFeeds[category.key], ...fetched],
      );
      isEgyptLoadingMore = false;
      emit(NewsEgyptSuccessState());
    } catch (_) {
      if (isClosed) return;
      isEgyptLoadingMore = false;
      _egyptHasMore.remove(category.key);
      emit(NewsEgyptSuccessState());
    }
  }

  /// Appends the next Arab World page (the combined feed only; single
  /// sources come from top-headlines, which has no paging here).
  Future<void> loadMoreArabWorld() async {
    if (isArabWorldLoadingMore || !arabWorldHasMore) return;
    if (selectedArabSourceId != null) return;
    isArabWorldLoadingMore = true;
    emit(NewsArabWorldLoadingState());
    try {
      final nextPage = _arabWorldPage + 1;
      final fetched = await _apiClient.getEverything(
        query: NewsQueries.arabWorldQuery,
        language: 'ar',
        sortBy: 'publishedAt',
        page: nextPage,
        pageSize: feedPageSize,
      );
      if (isClosed) return;
      _arabWorldPage = nextPage;
      arabWorldHasMore = fetched.length >= feedPageSize;
      _arabWorldArticles =
          dedupeArticles(<Article>[..._arabWorldArticles, ...fetched]);
      isArabWorldLoadingMore = false;
      emit(NewsArabWorldSuccessState());
    } catch (_) {
      if (isClosed) return;
      isArabWorldLoadingMore = false;
      arabWorldHasMore = false;
      emit(NewsArabWorldSuccessState());
    }
  }

  Future<void> loadMoreActiveFeed() {
    switch (currentSection) {
      case NewsSection.egypt:
        return loadMoreEgypt();
      case NewsSection.arabWorld:
        return loadMoreArabWorld();
      case NewsSection.world:
        return Future<void>.value();
    }
  }

  Future<void> loadArabSources({bool forceRefresh = false}) async {
    if (!forceRefresh && arabSources.isNotEmpty) return;
    try {
      final sources = await _apiClient.getSources(language: 'ar');
      if (isClosed) return;
      arabSources = sources;
      emit(NewsArabSourcesSuccessState());
    } catch (_) {
      // Non-fatal: the Arab World feed still works via `everything`.
    }
  }

  void selectArabSource(String? sourceId) {
    selectedArabSourceId = sourceId;
    arabWorldError = null;
    emit(NewsSectionChangeState());
    unawaited(loadArabWorldFeed());
  }

  Future<void> loadArabWorldFeed({bool forceRefresh = false}) async {
    final sourceId = selectedArabSourceId;
    if (!forceRefresh) {
      if (sourceId == null && _arabWorldArticles.isNotEmpty) {
        arabWorldError = null;
        emit(NewsArabWorldSuccessState());
        return;
      }
      if (sourceId != null && _arabSourceFeeds.containsKey(sourceId)) {
        arabWorldError = null;
        emit(NewsArabWorldSuccessState());
        return;
      }
    }

    final cacheKey = sourceId == null
        ? FeedCacheKeys.arabWorld
        : FeedCacheKeys.arabSource(sourceId);
    if (activeArabArticles.isEmpty) {
      final snapshot = _readCachedFeed(cacheKey);
      if (snapshot != null) {
        if (sourceId == null) {
          _arabWorldArticles = snapshot.articles;
        } else {
          _arabSourceFeeds[sourceId] = snapshot.articles;
        }
        feedsFromCache.add(cacheKey);
      }
    }

    isArabWorldLoading = true;
    arabWorldError = null;
    emit(NewsArabWorldLoadingState());

    try {
      List<Article> articles;
      if (sourceId == null) {
        final fetched = await _apiClient.getEverything(
          query: NewsQueries.arabWorldQuery,
          language: 'ar',
          sortBy: 'publishedAt',
          pageSize: feedPageSize,
        );
        if (isClosed) return;
        articles = dedupeArticles(fetched);
        _arabWorldArticles = articles;
        _arabWorldPage = 1;
        arabWorldHasMore = fetched.length >= feedPageSize;
      } else {
        articles = await _apiClient.getTopHeadlinesBySources([sourceId]);
        if (isClosed) return;
        articles = dedupeArticles(articles);
        _arabSourceFeeds[sourceId] = articles;
      }
      isArabWorldLoading = false;
      arabWorldError = null;
      emit(NewsArabWorldSuccessState());
      unawaited(_persistFeed(cacheKey, articles));
    } catch (error) {
      if (isClosed) return;
      isArabWorldLoading = false;
      if (activeArabArticles.isNotEmpty) {
        feedsFromCache.add(cacheKey);
        arabWorldError = null;
        emit(NewsArabWorldSuccessState());
      } else {
        arabWorldError = error.toString();
        emit(NewsArabWorldErrorState(error.toString()));
      }
    }
  }

  Future<void> loadWorldFeed({bool forceRefresh = false}) async {
    if (!forceRefresh && worldArticles.isNotEmpty) {
      worldError = null;
      emit(NewsWorldSuccessState());
      return;
    }

    if (worldArticles.isEmpty) {
      final snapshot = _readCachedFeed(FeedCacheKeys.world);
      if (snapshot != null) {
        worldArticles = snapshot.articles;
        feedsFromCache.add(FeedCacheKeys.world);
      }
    }

    isWorldLoading = true;
    worldError = null;
    emit(NewsWorldLoadingState());

    try {
      if (worldSourceIds.isEmpty || forceRefresh) {
        final enSources = await _apiClient.getSources(language: 'en');
        if (isClosed) return;
        worldSourceIds = NewsQueries.resolveWorldSourceIds(enSources);
      }
      if (worldSourceIds.isEmpty) {
        worldArticles = <Article>[];
        isWorldLoading = false;
        worldError = null;
        emit(NewsWorldSuccessState());
        return;
      }
      final articles = await _apiClient.getTopHeadlinesBySources(
        worldSourceIds,
      );
      if (isClosed) return;
      worldArticles = dedupeArticles(articles);
      isWorldLoading = false;
      worldError = null;
      emit(NewsWorldSuccessState());
      unawaited(_persistFeed(FeedCacheKeys.world, articles));
    } catch (error) {
      if (isClosed) return;
      isWorldLoading = false;
      if (worldArticles.isNotEmpty) {
        feedsFromCache.add(FeedCacheKeys.world);
        worldError = null;
        emit(NewsWorldSuccessState());
      } else {
        worldError = error.toString();
        emit(NewsWorldErrorState(error.toString()));
      }
    }
  }

  // --- Legacy category fields kept compatible ---

  /// Last error message per key (`general`, `sports`, ... `search`).
  final Map<String, String?> errors = <String, String?>{};

  List<Article> general = [];
  List<Article> sports = [];
  List<Article> business = [];
  List<Article> science = [];
  List<Article> technology = [];
  List<Article> health = [];
  List<Article> entertainment = [];
  List<Article> search = [];

  Timer? _searchDebounce;

  Future<void> _fetchCategory({
    required String key,
    required List<Article> current,
    required NewsStates loadingState,
    required NewsStates successState,
    required NewsStates Function(String error) errorState,
    required void Function(List<Article> articles) assign,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && current.isNotEmpty) {
      errors[key] = null;
      emit(successState);
      return;
    }
    emit(loadingState);
    if (NewsApiClient.apiKey.isEmpty) {
      final error = StateError(
        'NEWS_API_KEY is missing. Run the app with '
        '--dart-define=NEWS_API_KEY=<your NewsAPI key>.',
      );
      errors[key] = error.toString();
      emit(errorState(error.toString()));
      return;
    }
    try {
      final articles = await _apiClient.getTopHeadlines(key);
      if (isClosed) return;
      assign(articles);
      errors[key] = null;
      emit(successState);
    } catch (error) {
      if (isClosed) return;
      errors[key] = error.toString();
      emit(errorState(error.toString()));
    }
  }

  void getGeneral({bool forceRefresh = false}) {
    unawaited(loadEgyptFeed(forceRefresh: forceRefresh));
  }

  void getSports({bool forceRefresh = false}) {
    unawaited(
      _fetchCategory(
        key: 'sports',
        current: sports,
        loadingState: NewsGetSportsLoadingState(),
        successState: NewsGetSportsSuccessState(),
        errorState: (error) => NewsGetSportsErrorState(error),
        assign: (articles) => sports = articles,
        forceRefresh: forceRefresh,
      ),
    );
  }

  void getBusiness({bool forceRefresh = false}) {
    unawaited(
      _fetchCategory(
        key: 'business',
        current: business,
        loadingState: NewsGetBusinessLoadingState(),
        successState: NewsGetBusinessSuccessState(),
        errorState: (error) => NewsGetBusinessErrorState(error),
        assign: (articles) => business = articles,
        forceRefresh: forceRefresh,
      ),
    );
  }

  void getScience({bool forceRefresh = false}) {
    unawaited(
      _fetchCategory(
        key: 'science',
        current: science,
        loadingState: NewsGetScienceLoadingState(),
        successState: NewsGetScienceSuccessState(),
        errorState: (error) => NewsGetScienceErrorState(error),
        assign: (articles) => science = articles,
        forceRefresh: forceRefresh,
      ),
    );
  }

  void getTechnology({bool forceRefresh = false}) {
    unawaited(
      _fetchCategory(
        key: 'technology',
        current: technology,
        loadingState: NewsGetTechnologyLoadingState(),
        successState: NewsGetTechnologySuccessState(),
        errorState: (error) => NewsGetTechnologyErrorState(error),
        assign: (articles) => technology = articles,
        forceRefresh: forceRefresh,
      ),
    );
  }

  void getHealth({bool forceRefresh = false}) {
    unawaited(
      _fetchCategory(
        key: 'health',
        current: health,
        loadingState: NewsGetHealthLoadingState(),
        successState: NewsGetHealthSuccessState(),
        errorState: (error) => NewsGetHealthErrorState(error),
        assign: (articles) => health = articles,
        forceRefresh: forceRefresh,
      ),
    );
  }

  void getEntertainment({bool forceRefresh = false}) {
    unawaited(
      _fetchCategory(
        key: 'entertainment',
        current: entertainment,
        loadingState: NewsGetEntertainmentLoadingState(),
        successState: NewsGetEntertainmentSuccessState(),
        errorState: (error) => NewsGetEntertainmentErrorState(error),
        assign: (articles) => entertainment = articles,
        forceRefresh: forceRefresh,
      ),
    );
  }

  // --- Arabic-first Search & Recent Searches ---

  bool searchArabicOnly = true;

  /// NewsAPI `sortBy` for search: `publishedAt` (الأحدث) or `relevancy`
  /// (الأقرب لبحثك).
  String searchSortBy = 'publishedAt';
  List<String> recentSearches;

  void setSearchSort(String sortBy, {String currentQuery = ''}) {
    if (searchSortBy == sortBy) return;
    searchSortBy = sortBy;
    emit(NewsSearchConfigChangedState());
    final trimmed = currentQuery.trim();
    if (trimmed.isNotEmpty) {
      unawaited(runImmediateSearch(trimmed));
    }
  }

  void setSearchLanguage(bool arabicOnly, {String currentQuery = ''}) {
    if (searchArabicOnly == arabicOnly) return;
    searchArabicOnly = arabicOnly;
    emit(NewsSearchConfigChangedState());
    final trimmed = currentQuery.trim();
    if (trimmed.isNotEmpty) {
      unawaited(runImmediateSearch(trimmed));
    }
  }

  /// Search with a 500 ms debounce: one request after the user stops typing.
  void getSearch(String value) {
    _searchDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      search = <Article>[];
      errors['search'] = null;
      emit(NewsGetSearchSuccessState());
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      unawaited(_executeSearch(query));
    });
  }

  Future<void> runImmediateSearch(String value) async {
    _searchDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      search = <Article>[];
      errors['search'] = null;
      emit(NewsGetSearchSuccessState());
      return;
    }
    await _executeSearch(query);
  }

  Future<void> _executeSearch(String query) async {
    emit(NewsGetSearchLoadingState());
    try {
      search = await _apiClient.search(
        query,
        language: searchArabicOnly ? 'ar' : null,
        sortBy: searchSortBy,
      );
      if (isClosed) return;
      errors['search'] = null;
      await _recordRecentSearch(query);
      if (isClosed) return;
      emit(NewsGetSearchSuccessState());
    } catch (error) {
      if (isClosed) return;
      search = <Article>[];
      errors['search'] = error.toString();
      emit(NewsGetSearchErrorState(error.toString()));
    }
  }

  Future<void> _recordRecentSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;
    final updated = <String>[
      normalized,
      ...recentSearches.where(
        (item) => item.toLowerCase() != normalized.toLowerCase(),
      ),
    ];
    if (updated.length > maxRecentSearches) {
      updated.removeRange(maxRecentSearches, updated.length);
    }
    recentSearches = updated;
    await CacheHelper.putStringList(key: recentSearchesKey, value: updated);
  }

  Future<void> clearRecentSearches() async {
    recentSearches = <String>[];
    await CacheHelper.putStringList(
      key: recentSearchesKey,
      value: const <String>[],
    );
    if (!isClosed) {
      emit(NewsRecentSearchesChangedState());
    }
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  // --- Bookmarks (persisted in SharedPreferences as JSON) ---

  List<Article> savedArticles;

  static List<Article> decodeSavedArticles(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <Article>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Article>[];
      return decoded
          .whereType<Map>()
          .map((item) => Article.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return <Article>[];
    }
  }

  static String encodeSavedArticles(List<Article> articles) {
    return jsonEncode(articles.map((a) => a.toJson()).toList());
  }

  bool isSaved(Article article) {
    final key = article.bookmarkKey;
    return savedArticles.any((item) => item.bookmarkKey == key);
  }

  Future<void> toggleBookmark(Article article) async {
    final key = article.bookmarkKey;
    final existingIndex = savedArticles.indexWhere(
      (item) => item.bookmarkKey == key,
    );
    if (existingIndex >= 0) {
      savedArticles = List<Article>.from(savedArticles)
        ..removeAt(existingIndex);
    } else {
      savedArticles = <Article>[article, ...savedArticles];
    }
    await CacheHelper.putString(
      key: savedArticlesKey,
      value: encodeSavedArticles(savedArticles),
    );
    if (!isClosed) {
      emit(NewsBookmarksChangedState());
    }
  }

  Future<void> removeBookmark(Article article) async {
    final key = article.bookmarkKey;
    savedArticles =
        savedArticles.where((item) => item.bookmarkKey != key).toList();
    await CacheHelper.putString(
      key: savedArticlesKey,
      value: encodeSavedArticles(savedArticles),
    );
    if (!isClosed) {
      emit(NewsBookmarksChangedState());
    }
  }

  Future<void> clearSavedArticles() async {
    savedArticles = <Article>[];
    await CacheHelper.putString(
      key: savedArticlesKey,
      value: encodeSavedArticles(savedArticles),
    );
    if (!isClosed) {
      emit(NewsBookmarksChangedState());
    }
  }

  // --- Notifications (local, deduped, honest scope) ---

  NotificationPreferences notificationPreferences;
  List<NotificationInboxItem> notificationInbox;

  int get unreadNotificationCount =>
      notificationInbox.where((item) => !item.isRead).length;

  /// Wires the notification tap handler (opens the article). Called once
  /// from the app root, which owns the navigator.
  void initializeNotifications({
    void Function(Article article)? onNotificationTap,
  }) {
    unawaited(
      _notificationService.initialize(onNotificationTap: onNotificationTap),
    );
  }

  static String _seenHeadlinesKey(NotificationCategory category) =>
      'notif_seen_${category.key}';

  /// Toggles one category. Enabling requests the platform permission and
  /// returns whether it was granted so the UI can explain a denial.
  Future<bool> setNotificationCategory(
    NotificationCategory category,
    bool enabled,
  ) async {
    notificationPreferences = notificationPreferences.withCategory(
      category,
      enabled,
    );
    await CacheHelper.putString(
      key: notificationPreferencesKey,
      value: notificationPreferences.encode(),
    );
    if (!isClosed) emit(NewsNotificationsChangedState());
    if (!enabled) return true;
    return _notificationService.requestPermission();
  }

  Future<void> setQuietHours(bool enabled) async {
    notificationPreferences =
        notificationPreferences.copyWith(quietHoursEnabled: enabled);
    await CacheHelper.putString(
      key: notificationPreferencesKey,
      value: notificationPreferences.encode(),
    );
    if (!isClosed) emit(NewsNotificationsChangedState());
  }

  Future<void> markAllNotificationsRead() async {
    if (unreadNotificationCount == 0) return;
    notificationInbox =
        notificationInbox.map((item) => item.copyWith(isRead: true)).toList();
    await _persistNotificationInbox();
    if (!isClosed) emit(NewsNotificationsChangedState());
  }

  Future<void> markNotificationRead(NotificationInboxItem item) async {
    notificationInbox = notificationInbox
        .map(
          (entry) => entry.key == item.key && entry.category == item.category
              ? entry.copyWith(isRead: true)
              : entry,
        )
        .toList();
    await _persistNotificationInbox();
    if (!isClosed) emit(NewsNotificationsChangedState());
  }

  Future<void> clearNotificationInbox() async {
    notificationInbox = <NotificationInboxItem>[];
    await _persistNotificationInbox();
    if (!isClosed) emit(NewsNotificationsChangedState());
  }

  Future<void> _persistNotificationInbox() {
    return CacheHelper.putString(
      key: notificationInboxKey,
      value: NotificationInboxItem.encodeList(notificationInbox),
    );
  }

  /// Compares a freshly loaded Egypt feed with the headlines already seen
  /// for its notification category. Only a genuinely new top headline in
  /// an enabled category creates an inbox item + local notification.
  Future<void> _checkHeadlinesForNotifications(
    String egyptCategoryKey,
    List<Article> articles,
  ) async {
    final category = NotificationCategory.fromEgyptCategoryKey(
      egyptCategoryKey,
    );
    if (category == null) return;

    final seenKeys = CacheHelper.getStringList(
      key: _seenHeadlinesKey(category),
    );
    final result = checkForNewHeadline(articles: articles, seenKeys: seenKeys);
    await CacheHelper.putStringList(
      key: _seenHeadlinesKey(category),
      value: result.updatedSeenKeys,
    );

    final newArticle = result.newArticle;
    if (newArticle == null) return;
    if (!notificationPreferences.isEnabled(category)) return;

    final alreadyInInbox = notificationInbox.any(
      (item) => item.key == newArticle.bookmarkKey && item.category == category,
    );
    if (!alreadyInInbox) {
      notificationInbox = <NotificationInboxItem>[
        NotificationInboxItem(
          article: newArticle,
          category: category,
          receivedAt: DateTime.now(),
        ),
        ...notificationInbox,
      ];
      if (notificationInbox.length > maxNotificationInboxItems) {
        notificationInbox = notificationInbox.sublist(
          0,
          maxNotificationInboxItems,
        );
      }
      await _persistNotificationInbox();
      if (!isClosed) emit(NewsNotificationsChangedState());
    }

    // Quiet hours: the headline still lands in the inbox above, it just
    // does not buzz the phone at night.
    if (notificationPreferences.isQuietAt(DateTime.now())) return;
    await _notificationService.showHeadline(
      category: category,
      article: newArticle,
    );
  }

  // --- Followed topics («اهتماماتي») ---

  List<String> followedTopicKeys;
  List<String> customTopics;
  List<Article> interestsArticles = <Article>[];
  bool isInterestsLoading = false;
  String? interestsError;
  int _interestsPage = 1;
  bool interestsHasMore = false;
  bool isInterestsLoadingMore = false;

  bool get followsAnyTopic =>
      followedTopicKeys.isNotEmpty || customTopics.isNotEmpty;

  bool isFollowingTopic(String key) => followedTopicKeys.contains(key);

  Future<void> toggleFollowedTopic(String key) async {
    followedTopicKeys = isFollowingTopic(key)
        ? followedTopicKeys.where((item) => item != key).toList()
        : <String>[...followedTopicKeys, key];
    await CacheHelper.putStringList(
      key: followedTopicsKey,
      value: followedTopicKeys,
    );
    if (!isClosed) emit(NewsInterestsChangedState());
    unawaited(loadInterestsFeed(forceRefresh: true));
  }

  Future<void> addCustomTopic(String topic) async {
    final trimmed = topic.trim();
    if (trimmed.isEmpty) return;
    if (customTopics.any(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    )) {
      return;
    }
    customTopics = <String>[...customTopics, trimmed];
    await CacheHelper.putStringList(
      key: customTopicsKey,
      value: customTopics,
    );
    if (!isClosed) emit(NewsInterestsChangedState());
    unawaited(loadInterestsFeed(forceRefresh: true));
  }

  Future<void> removeCustomTopic(String topic) async {
    customTopics = customTopics.where((item) => item != topic).toList();
    await CacheHelper.putStringList(
      key: customTopicsKey,
      value: customTopics,
    );
    if (!isClosed) emit(NewsInterestsChangedState());
    unawaited(loadInterestsFeed(forceRefresh: true));
  }

  String? get _interestsQuery => buildInterestsQuery(
        followedKeys: followedTopicKeys,
        customTopics: customTopics,
      );

  Future<void> loadInterestsFeed({bool forceRefresh = false}) async {
    final query = _interestsQuery;
    if (query == null) {
      interestsArticles = <Article>[];
      interestsError = null;
      interestsHasMore = false;
      if (!isClosed) emit(NewsInterestsChangedState());
      return;
    }
    if (!forceRefresh && interestsArticles.isNotEmpty) return;
    isInterestsLoading = true;
    interestsError = null;
    emit(NewsInterestsChangedState());
    try {
      final fetched = await _apiClient.getEverything(
        query: query,
        language: 'ar',
        sortBy: 'publishedAt',
        pageSize: feedPageSize,
      );
      if (isClosed) return;
      interestsArticles = dedupeArticles(fetched);
      _interestsPage = 1;
      interestsHasMore = fetched.length >= feedPageSize;
      isInterestsLoading = false;
      emit(NewsInterestsChangedState());
    } catch (error) {
      if (isClosed) return;
      isInterestsLoading = false;
      if (interestsArticles.isEmpty) {
        interestsError = error.toString();
      }
      emit(NewsInterestsChangedState());
    }
  }

  Future<void> loadMoreInterests() async {
    final query = _interestsQuery;
    if (query == null || isInterestsLoadingMore || !interestsHasMore) {
      return;
    }
    isInterestsLoadingMore = true;
    emit(NewsInterestsChangedState());
    try {
      final nextPage = _interestsPage + 1;
      final fetched = await _apiClient.getEverything(
        query: query,
        language: 'ar',
        sortBy: 'publishedAt',
        page: nextPage,
        pageSize: feedPageSize,
      );
      if (isClosed) return;
      _interestsPage = nextPage;
      interestsHasMore = fetched.length >= feedPageSize;
      interestsArticles =
          dedupeArticles(<Article>[...interestsArticles, ...fetched]);
      isInterestsLoadingMore = false;
      emit(NewsInterestsChangedState());
    } catch (_) {
      if (isClosed) return;
      isInterestsLoadingMore = false;
      interestsHasMore = false;
      emit(NewsInterestsChangedState());
    }
  }

  /// Readable export of the saved articles for sharing/backup.
  String buildSavedExportText() {
    if (savedArticles.isEmpty) return '';
    final buffer = StringBuffer('محفوظاتي من أخبار دلوقتي 📰\n');
    for (final article in savedArticles) {
      final title = article.title?.trim() ?? '';
      final url = article.url?.trim() ?? '';
      if (title.isEmpty && url.isEmpty) continue;
      buffer.writeln();
      if (title.isNotEmpty) buffer.writeln('• $title');
      if (url.isNotEmpty) buffer.writeln(url);
    }
    return buffer.toString().trim();
  }

  // --- Reading history & article font size ---

  List<ReadingHistoryEntry> readingHistory;
  double articleFontScale;

  static List<ReadingHistoryEntry> decodeReadingHistory(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <ReadingHistoryEntry>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <ReadingHistoryEntry>[];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                ReadingHistoryEntry.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      return <ReadingHistoryEntry>[];
    }
  }

  Future<void> recordArticleRead(Article article) async {
    if ((article.title?.trim().isEmpty ?? true)) return;
    readingHistory = recordReadingHistory(
      readingHistory,
      article,
      readAt: DateTime.now(),
      maxEntries: maxReadingHistoryEntries,
    );
    await CacheHelper.putString(
      key: readingHistoryKey,
      value: jsonEncode(readingHistory.map((entry) => entry.toJson()).toList()),
    );
    if (!isClosed) emit(NewsHistoryChangedState());
  }

  Future<void> clearReadingHistory() async {
    readingHistory = <ReadingHistoryEntry>[];
    await CacheHelper.putString(key: readingHistoryKey, value: '[]');
    if (!isClosed) emit(NewsHistoryChangedState());
  }

  Future<void> setArticleFontScale(double scale) async {
    articleFontScale = ArticleFontScale.normalize(scale);
    await CacheHelper.saveData(
      key: articleFontScaleKey,
      value: articleFontScale,
    );
    if (!isClosed) emit(NewsSettingsChangedState());
  }

  /// User-chosen appearance; [AppThemePreference.system] by default on
  /// new installs, migrated from the legacy `isDark` boolean otherwise.
  AppThemePreference themePreference;

  /// Effective dark flag for explicit light/dark choices. Kept for the
  /// home header toggle; under [AppThemePreference.system] the header
  /// reads the platform brightness from the theme instead.
  bool get isDark => themePreference == AppThemePreference.dark;

  Future<void> setThemePreference(AppThemePreference preference) async {
    themePreference = preference;
    if (!isClosed) emit(AppChangeModeState());
    await CacheHelper.putString(
      key: themePreferenceKey,
      value: preference.name,
    );
    // Keep the legacy boolean in sync for older installs / downgrades.
    if (preference != AppThemePreference.system) {
      await CacheHelper.putBoolean(
        key: 'isDark',
        value: preference == AppThemePreference.dark,
      );
    }
  }

  /// Legacy entry point kept compatible: `fromShared` seeds the
  /// preference only when nothing was stored yet, and a bare call (the
  /// home header toggle) flips between explicit light and dark.
  void changeAppMode({bool? fromShared}) {
    if (fromShared != null) {
      if (CacheHelper.getString(key: themePreferenceKey) == null) {
        themePreference =
            fromShared ? AppThemePreference.dark : AppThemePreference.light;
      }
      emit(AppChangeModeState());
      return;
    }
    final next = themePreference == AppThemePreference.dark
        ? AppThemePreference.light
        : AppThemePreference.dark;
    unawaited(setThemePreference(next));
  }
}
