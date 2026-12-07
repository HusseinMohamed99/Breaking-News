import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/network/remote/news_queries.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';

/// Home discovery body with Arabic section switcher (`مصر` / `العالم العربي` /
/// `العالم`), Egypt category chips, Arab World sources strip, and pull-to-refresh.
class HomeDiscoveryScreen extends StatelessWidget {
  const HomeDiscoveryScreen({
    super.key,
    required this.cubit,
  });

  final NewsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);

    return Column(
      children: [
        _SectionSwitcher(
          selected: cubit.currentSection,
          onSelect: cubit.selectSection,
        ),
        if (cubit.currentSection == NewsSection.egypt)
          _HorizontalFilterBar(
            palette: palette,
            children: List.generate(
              NewsQueries.egyptCategories.length,
              (index) {
                final category = NewsQueries.egyptCategories[index];
                return Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: index < NewsQueries.egyptCategories.length - 1 ? 8 : 0,
                  ),
                  child: CategoryChip(
                    label: category.label,
                    isSelected: cubit.selectedEgyptCategoryIndex == index,
                    onTap: () => cubit.selectEgyptCategory(index),
                  ),
                );
              },
            ),
          )
        else if (cubit.currentSection == NewsSection.arabWorld &&
            cubit.arabSources.isNotEmpty)
          _HorizontalFilterBar(
            palette: palette,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: CategoryChip(
                  label: 'الكل',
                  isSelected: cubit.selectedArabSourceId == null,
                  onTap: () => cubit.selectArabSource(null),
                ),
              ),
              ...List.generate(
                cubit.arabSources.length,
                (index) {
                  final source = cubit.arabSources[index];
                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: index < cubit.arabSources.length - 1 ? 8 : 0,
                    ),
                    child: CategoryChip(
                      label: source.name,
                      isSelected: cubit.selectedArabSourceId == source.id,
                      onTap: () => cubit.selectArabSource(source.id),
                    ),
                  );
                },
              ),
            ],
          ),
        Expanded(
          child: switch (cubit.currentSection) {
            NewsSection.egypt => articleBuilder(
                context,
                list: cubit.egyptArticles,
                isLoading: cubit.isEgyptLoading,
                error: cubit.egyptError,
                sectionLabel: NewsSection.egypt.label,
                onRetry: () => cubit.loadEgyptFeed(forceRefresh: true),
                onRefresh: () => cubit.loadEgyptFeed(forceRefresh: true),
              ),
            NewsSection.arabWorld => articleBuilder(
                context,
                list: cubit.activeArabArticles,
                isLoading: cubit.isArabWorldLoading,
                error: cubit.arabWorldError,
                sectionLabel: NewsSection.arabWorld.label,
                onRetry: () => cubit.loadArabWorldFeed(forceRefresh: true),
                onRefresh: () => cubit.loadArabWorldFeed(forceRefresh: true),
              ),
            NewsSection.world => articleBuilder(
                context,
                list: cubit.worldArticles,
                isLoading: cubit.isWorldLoading,
                error: cubit.worldError,
                sectionLabel: NewsSection.world.label,
                onRetry: () => cubit.loadWorldFeed(forceRefresh: true),
                onRefresh: () => cubit.loadWorldFeed(forceRefresh: true),
              ),
          },
        ),
      ],
    );
  }
}

class _SectionSwitcher extends StatelessWidget {
  const _SectionSwitcher({
    required this.selected,
    required this.onSelect,
  });

  final NewsSection selected;
  final ValueChanged<NewsSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(
          bottom: BorderSide(color: palette.rule, width: 1),
        ),
      ),
      child: Row(
        children: NewsSection.values.map((section) {
          final isSelected = section == selected;
          return Expanded(
            child: InkWell(
              onTap: () => onSelect(section),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? palette.accent : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  section.label,
                  style: (isSelected
                          ? PressTextStyles.title(color: palette.ink)
                          : PressTextStyles.label(color: palette.inkSecondary))
                      .copyWith(fontSize: 15),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HorizontalFilterBar extends StatelessWidget {
  const _HorizontalFilterBar({
    required this.palette,
    required this.children,
  });

  final PressPalette palette;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(
          bottom: BorderSide(color: palette.rule, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: children),
      ),
    );
  }
}
