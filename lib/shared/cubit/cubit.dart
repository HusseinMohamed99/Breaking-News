import 'dart:async';

import 'package:breaking_news/modules/business/business_screen.dart';
import 'package:breaking_news/modules/entertainment/entertainment_screen.dart';
import 'package:breaking_news/modules/general/general_screen.dart';
import 'package:breaking_news/modules/health/health_screen.dart';
import 'package:breaking_news/modules/science/science_screen.dart';
import 'package:breaking_news/modules/sports/sports_screen.dart';
import 'package:breaking_news/modules/technology/technology_screen.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/network/remote/dio_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewsCubit extends Cubit<NewsStates> {
  NewsCubit() : super(NewsInitialState());

  static NewsCubit get(context) => BlocProvider.of(context);

  final NewsApiClient _apiClient = NewsApiClient();

  int currentIndex = 0;
  List<String> title = [
    'General',
    'Sports',
    'Business',
    'Science',
    'Technology',
    'Health',
    'Entertainment',
  ];

  List<BottomNavigationBarItem> bottomItems = [
    const BottomNavigationBarItem(
      icon: Icon(
        Icons.home_outlined,
      ),
      label: 'General',
    ),
    const BottomNavigationBarItem(
      icon: Icon(
        Icons.sports_basketball_sharp,
      ),
      label: 'Sports',
    ),
    const BottomNavigationBarItem(
      icon: Icon(
        Icons.business,
      ),
      label: 'Business',
    ),
    const BottomNavigationBarItem(
      icon: Icon(
        Icons.science_outlined,
      ),
      label: 'Science',
    ),
    const BottomNavigationBarItem(
      icon: Icon(
        Icons.laptop,
      ),
      label: 'Technology',
    ),
    const BottomNavigationBarItem(
      icon: Icon(
        Icons.health_and_safety_outlined,
      ),
      label: 'Health',
    ),
    const BottomNavigationBarItem(
        icon: Icon(
          Icons.games_outlined,
        ),
        label: 'Entertainment'),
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
    if (index == 1) getSports();
    if (index == 2) getBusiness();
    if (index == 3) getScience();
    if (index == 4) getTechnology();
    if (index == 5) getHealth();
    if (index == 6) getEntertainment();

    emit(NewsBottomNavState());
  }

  /// Last error message per key (`general`, `sports`, ... `search`).
  /// `null` means the last fetch for that key succeeded (or never ran).
  /// Screens read this to show an error state with a retry button.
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

  /// Single generic fetch backing every category method.
  ///
  /// An empty response is a valid empty list, never a crash: no code here
  /// (or in the UI) indexes into a list without checking it first.
  /// Already-loaded categories are returned from cache unless
  /// [forceRefresh] is `true` (used by the retry button).
  Future<void> _fetchCategory({
    required String key,
    required List<Article> current,
    required NewsStates loadingState,
    required NewsStates successState,
    required NewsStates Function(String error) errorState,
    required void Function(List<Article> articles) assign,
    bool forceRefresh = false,
  }) async {
    emit(loadingState);
    if (!forceRefresh && current.isNotEmpty) {
      emit(successState);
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
    unawaited(_fetchCategory(
      key: 'general',
      current: general,
      loadingState: NewsGetGeneralLoadingState(),
      successState: NewsGetGeneralSuccessState(),
      errorState: (error) => NewsGetGeneralErrorState(error),
      assign: (articles) => general = articles,
      forceRefresh: forceRefresh,
    ));
  }

  void getSports({bool forceRefresh = false}) {
    unawaited(_fetchCategory(
      key: 'sports',
      current: sports,
      loadingState: NewsGetSportsLoadingState(),
      successState: NewsGetSportsSuccessState(),
      errorState: (error) => NewsGetSportsErrorState(error),
      assign: (articles) => sports = articles,
      forceRefresh: forceRefresh,
    ));
  }

  void getBusiness({bool forceRefresh = false}) {
    unawaited(_fetchCategory(
      key: 'business',
      current: business,
      loadingState: NewsGetBusinessLoadingState(),
      successState: NewsGetBusinessSuccessState(),
      errorState: (error) => NewsGetBusinessErrorState(error),
      assign: (articles) => business = articles,
      forceRefresh: forceRefresh,
    ));
  }

  void getScience({bool forceRefresh = false}) {
    unawaited(_fetchCategory(
      key: 'science',
      current: science,
      loadingState: NewsGetScienceLoadingState(),
      successState: NewsGetScienceSuccessState(),
      errorState: (error) => NewsGetScienceErrorState(error),
      assign: (articles) => science = articles,
      forceRefresh: forceRefresh,
    ));
  }

  void getTechnology({bool forceRefresh = false}) {
    unawaited(_fetchCategory(
      key: 'technology',
      current: technology,
      loadingState: NewsGetTechnologyLoadingState(),
      successState: NewsGetTechnologySuccessState(),
      errorState: (error) => NewsGetTechnologyErrorState(error),
      assign: (articles) => technology = articles,
      forceRefresh: forceRefresh,
    ));
  }

  void getHealth({bool forceRefresh = false}) {
    unawaited(_fetchCategory(
      key: 'health',
      current: health,
      loadingState: NewsGetHealthLoadingState(),
      successState: NewsGetHealthSuccessState(),
      errorState: (error) => NewsGetHealthErrorState(error),
      assign: (articles) => health = articles,
      forceRefresh: forceRefresh,
    ));
  }

  void getEntertainment({bool forceRefresh = false}) {
    unawaited(_fetchCategory(
      key: 'entertainment',
      current: entertainment,
      loadingState: NewsGetEntertainmentLoadingState(),
      successState: NewsGetEntertainmentSuccessState(),
      errorState: (error) => NewsGetEntertainmentErrorState(error),
      assign: (articles) => entertainment = articles,
      forceRefresh: forceRefresh,
    ));
  }

  /// Search with a 500 ms debounce: one request after the user stops typing,
  /// not one per keystroke. An empty query clears the results.
  void getSearch(String value) {
    _searchDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      search = <Article>[];
      errors['search'] = null;
      emit(NewsGetSearchSuccessState());
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      emit(NewsGetSearchLoadingState());
      try {
        search = await _apiClient.search(query);
        if (isClosed) return;
        errors['search'] = null;
        emit(NewsGetSearchSuccessState());
      } catch (error) {
        if (isClosed) return;
        search = <Article>[];
        errors['search'] = error.toString();
        emit(NewsGetSearchErrorState(error.toString()));
      }
    });
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }

  bool isDark = false;

  void changeAppMode({bool? fromShared}) {
    if (fromShared != null) {
      isDark = fromShared;
      emit(AppChangeModeState());
    } else {
      isDark = !isDark;
      CacheHelper.putBoolean(key: 'isDark', value: isDark).then((value) {
        emit(AppChangeModeState());
      });
    }
  }
}
