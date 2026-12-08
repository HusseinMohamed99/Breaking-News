import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _applyRecentSearch(NewsCubit cubit, String query) {
    searchController.text = query;
    searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: query.length),
    );
    cubit.runImmediateSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = NewsCubit.get(context);
        final palette = DlwaqtiColors.of(context);
        final hasQuery = searchController.text.trim().isNotEmpty;

        final body = SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.showAppBar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    'بحث',
                    style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: TextFormField(
                  controller: searchController,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.search,
                  style: DlwaqtiTextStyles.body(color: palette.ink),
                  onChanged: (value) {
                    setState(() {});
                    cubit.getSearch(value);
                  },
                  onFieldSubmitted: cubit.runImmediateSearch,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال كلمة للبحث';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: palette.muted,
                      size: 22,
                    ),
                    suffixIcon: hasQuery
                        ? IconButton(
                            tooltip: 'مسح',
                            onPressed: () {
                              searchController.clear();
                              setState(() {});
                              cubit.getSearch('');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              color: palette.muted,
                              size: 20,
                            ),
                          )
                        : null,
                    labelText: 'ابحث عن الأخبار',
                    labelStyle: DlwaqtiTextStyles.body(color: palette.muted),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: Row(
                  children: [
                    _DlwaqtiPill(
                      label: 'العربية',
                      isSelected: cubit.searchArabicOnly,
                      onTap: () => cubit.setSearchLanguage(
                        true,
                        currentQuery: searchController.text,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DlwaqtiPill(
                      label: 'كل اللغات',
                      isSelected: !cubit.searchArabicOnly,
                      onTap: () => cubit.setSearchLanguage(
                        false,
                        currentQuery: searchController.text,
                      ),
                    ),
                    const Spacer(),
                    _DlwaqtiPill(
                      label: 'الأحدث',
                      isSelected: cubit.searchSortBy == 'publishedAt',
                      onTap: () => cubit.setSearchSort(
                        'publishedAt',
                        currentQuery: searchController.text,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DlwaqtiPill(
                      label: 'الأقرب',
                      isSelected: cubit.searchSortBy == 'relevancy',
                      onTap: () => cubit.setSearchSort(
                        'relevancy',
                        currentQuery: searchController.text,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: !hasQuery
                    ? _RecentSearchesView(
                        recentSearches: cubit.recentSearches,
                        onSelect: (query) => _applyRecentSearch(cubit, query),
                        onClear: cubit.clearRecentSearches,
                      )
                    : articleBuilder(
                        context,
                        list: cubit.search,
                        isSearch: true,
                        showHeroAndRail: false,
                        sectionLabel: 'بحث',
                        isLoading: state is NewsGetSearchLoadingState,
                        error: cubit.errors['search'],
                        onRetry: () =>
                            cubit.runImmediateSearch(searchController.text),
                        onRefresh: () =>
                            cubit.runImmediateSearch(searchController.text),
                      ),
              ),
            ],
          ),
        );

        if (!widget.showAppBar) {
          return body;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'بحث',
              style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
            ),
          ),
          body: body,
        );
      },
    );
  }
}

class _DlwaqtiPill extends StatelessWidget {
  const _DlwaqtiPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Material(
      color: isSelected ? palette.primary : palette.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? palette.primary : palette.border,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: DlwaqtiTextStyles.boldLabel(
              color: isSelected ? palette.onPrimary : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentSearchesView extends StatelessWidget {
  const _RecentSearchesView({
    required this.recentSearches,
    required this.onSelect,
    required this.onClear,
  });

  final List<String> recentSearches;
  final ValueChanged<String> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    if (recentSearches.isEmpty) {
      return const EmptyState(
        icon: Icons.search_rounded,
        message: 'ابحث في الأخبار العربية والعالمية.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'عمليات البحث الأخيرة',
              style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
            ),
            TextButton(
              onPressed: onClear,
              child: Text(
                'مسح الكل',
                style: DlwaqtiTextStyles.boldLabel(color: palette.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recentSearches
              .map(
                (query) => _DlwaqtiPill(
                  label: query,
                  isSelected: false,
                  onTap: () => onSelect(query),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
