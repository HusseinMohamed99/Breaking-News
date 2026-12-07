import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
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
        final palette = PressColors.of(context);
        final hasQuery = searchController.text.trim().isNotEmpty;

        final body = Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextFormField(
                controller: searchController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.search,
                style: PressTextStyles.body(color: palette.ink),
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
                    Icons.search,
                    color: palette.inkSecondary,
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
                            color: palette.inkSecondary,
                            size: 20,
                          ),
                        )
                      : null,
                  labelText: 'ابحث عن الأخبار',
                  labelStyle: PressTextStyles.body(
                    color: palette.inkSecondary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  CategoryChip(
                    label: 'العربية',
                    isSelected: cubit.searchArabicOnly,
                    onTap: () => cubit.setSearchLanguage(
                      true,
                      currentQuery: searchController.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CategoryChip(
                    label: 'كل اللغات',
                    isSelected: !cubit.searchArabicOnly,
                    onTap: () => cubit.setSearchLanguage(
                      false,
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
                      showCarousel: false,
                      sectionLabel: 'بحث',
                      isLoading: state is NewsGetSearchLoadingState,
                      error: cubit.errors['search'],
                      onRetry: () =>
                          cubit.runImmediateSearch(searchController.text),
                    ),
            ),
          ],
        );

        if (!widget.showAppBar) {
          return body;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'بحث',
              style: PressTextStyles.headline(color: palette.ink),
            ),
          ),
          body: body,
        );
      },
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
    final palette = PressColors.of(context);

    if (recentSearches.isEmpty) {
      return const EmptyState(
        icon: Icons.search_rounded,
        message: 'ابحث في الأخبار العربية والعالمية.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        SectionHeader(
          title: 'عمليات البحث الأخيرة',
          trailing: TextButton(
            onPressed: onClear,
            child: Text(
              'مسح الكل',
              style: PressTextStyles.meta(color: palette.accent),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: recentSearches
              .map(
                (query) => CategoryChip(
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
