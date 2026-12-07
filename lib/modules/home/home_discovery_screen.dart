import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/network/remote/news_queries.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Dlwaqti home discovery screen with greeting + wordmark header, circular bell
/// refresh button, breaking pulse bar, 66px story rings, hero card, top-now
/// rail, and latest news list.
class HomeDiscoveryScreen extends StatelessWidget {
  const HomeDiscoveryScreen({
    super.key,
    required this.cubit,
  });

  final NewsCubit cubit;

  String get _activeSectionLabel {
    switch (cubit.currentSection) {
      case NewsSection.egypt:
        final cat = cubit.activeEgyptCategory;
        if (cat.key == 'all') return NewsSection.egypt.label;
        return '${NewsSection.egypt.label} • ${cat.label}';
      case NewsSection.arabWorld:
        if (cubit.selectedArabSourceId == null) {
          return NewsSection.arabWorld.label;
        }
        final source = cubit.arabSources.firstWhere(
          (s) => s.id == cubit.selectedArabSourceId,
          orElse: () => cubit.arabSources.first,
        );
        return '${NewsSection.arabWorld.label} • ${source.name}';
      case NewsSection.world:
        return NewsSection.world.label;
    }
  }

  List<Article> get _activeArticles => switch (cubit.currentSection) {
        NewsSection.egypt => cubit.egyptArticles,
        NewsSection.arabWorld => cubit.activeArabArticles,
        NewsSection.world => cubit.worldArticles,
      };

  List<StoryRingItem> _buildStoryRings() {
    final items = <StoryRingItem>[
      StoryRingItem(
        id: 'section_egypt',
        emoji: '🇪🇬',
        label: 'مصر',
        isSelected: cubit.currentSection == NewsSection.egypt &&
            cubit.selectedEgyptCategoryIndex == 0,
        onTap: () {
          if (cubit.currentSection != NewsSection.egypt) {
            cubit.selectedEgyptCategoryIndex = 0;
            cubit.selectSection(NewsSection.egypt);
          } else {
            cubit.selectEgyptCategory(0);
          }
        },
      ),
      StoryRingItem(
        id: 'section_arab_world',
        emoji: '🌍',
        label: 'العالم العربي',
        isSelected: cubit.currentSection == NewsSection.arabWorld &&
            cubit.selectedArabSourceId == null,
        onTap: () {
          if (cubit.currentSection != NewsSection.arabWorld) {
            cubit.selectedArabSourceId = null;
            cubit.selectSection(NewsSection.arabWorld);
          } else {
            cubit.selectArabSource(null);
          }
        },
      ),
      StoryRingItem(
        id: 'section_world',
        emoji: '🌐',
        label: 'العالم',
        isSelected: cubit.currentSection == NewsSection.world,
        onTap: () => cubit.selectSection(NewsSection.world),
      ),
    ];

    if (cubit.currentSection == NewsSection.egypt) {
      for (var i = 0; i < NewsQueries.egyptCategories.length; i++) {
        final category = NewsQueries.egyptCategories[i];
        if (category.key == 'all') continue;
        final emoji = switch (category.key) {
          'sports' => '⚽',
          'health' => '💚',
          _ => '📰',
        };
        items.add(
          StoryRingItem(
            id: 'cat_${category.key}',
            emoji: emoji,
            label: category.label,
            isSelected: cubit.selectedEgyptCategoryIndex == i,
            onTap: () => cubit.selectEgyptCategory(i),
          ),
        );
      }
    } else if (cubit.currentSection == NewsSection.arabWorld) {
      for (final source in cubit.arabSources) {
        items.add(
          StoryRingItem(
            id: 'src_${source.id}',
            emoji: '📰',
            label: source.name,
            isSelected: cubit.selectedArabSourceId == source.id,
            onTap: () => cubit.selectArabSource(source.id),
          ),
        );
      }
    }

    items.add(
      StoryRingItem(
        id: 'action_search',
        emoji: '🔍',
        label: 'بحث',
        isSelected: false,
        onTap: () => cubit.changeBottomNavBar(1),
      ),
    );

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final activeArticles = _activeArticles;
    final topSlivers = <Widget>[
      SliverToBoxAdapter(
        child: SafeArea(
          bottom: false,
          child: _DlwaqtiHomeHeader(
            isDark: cubit.isDark,
            onToggleTheme: () => cubit.changeAppMode(),
            onRefreshBell: () => cubit.refreshCurrentSection(),
          ),
        ),
      ),
      if (activeArticles.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: BreakingPulseBar(
              article: activeArticles.first,
              sectionLabel: _activeSectionLabel,
            ),
          ),
        ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: StoriesRingsRow(items: _buildStoryRings()),
        ),
      ),
    ];

    return switch (cubit.currentSection) {
      NewsSection.egypt => articleBuilder(
          context,
          list: cubit.egyptArticles,
          isLoading: cubit.isEgyptLoading,
          error: cubit.egyptError,
          sectionLabel: _activeSectionLabel,
          topSlivers: topSlivers,
          onRetry: () => cubit.loadEgyptFeed(forceRefresh: true),
          onRefresh: () => cubit.loadEgyptFeed(forceRefresh: true),
        ),
      NewsSection.arabWorld => articleBuilder(
          context,
          list: cubit.activeArabArticles,
          isLoading: cubit.isArabWorldLoading,
          error: cubit.arabWorldError,
          sectionLabel: _activeSectionLabel,
          topSlivers: topSlivers,
          onRetry: () => cubit.loadArabWorldFeed(forceRefresh: true),
          onRefresh: () => cubit.loadArabWorldFeed(forceRefresh: true),
        ),
      NewsSection.world => articleBuilder(
          context,
          list: cubit.worldArticles,
          isLoading: cubit.isWorldLoading,
          error: cubit.worldError,
          sectionLabel: _activeSectionLabel,
          topSlivers: topSlivers,
          onRetry: () => cubit.loadWorldFeed(forceRefresh: true),
          onRefresh: () => cubit.loadWorldFeed(forceRefresh: true),
        ),
    };
  }
}

class _DlwaqtiHomeHeader extends StatelessWidget {
  const _DlwaqtiHomeHeader({
    required this.isDark,
    required this.onToggleTheme,
    required this.onRefreshBell,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onRefreshBell;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  arabicGreeting(),
                  style: DlwaqtiTextStyles.label(color: palette.muted),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'أخبار ',
                        style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                      ),
                      TextSpan(
                        text: 'دلوقتي',
                        style:
                            DlwaqtiTextStyles.wordmark(color: palette.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _CircularHeaderButton(
            tooltip: 'تبديل المظهر',
            onTap: onToggleTheme,
            icon: isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
          ),
          const SizedBox(width: 10),
          _CircularHeaderButton(
            tooltip: 'تحديث الأخبار',
            onTap: onRefreshBell,
            icon: Icons.notifications_none_rounded,
            showRedDot: true,
          ),
        ],
      ),
    );
  }
}

class _CircularHeaderButton extends StatelessWidget {
  const _CircularHeaderButton({
    required this.tooltip,
    required this.onTap,
    required this.icon,
    this.showRedDot = false,
  });

  final String tooltip;
  final VoidCallback onTap;
  final IconData icon;
  final bool showRedDot;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Tooltip(
      message: tooltip,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: palette.card,
          shape: BoxShape.circle,
          border: Border.all(color: palette.border, width: 1.5),
          boxShadow: palette.softShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 22, color: palette.ink),
                if (showRedDot)
                  PositionedDirectional(
                    top: 10,
                    end: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: palette.breakingRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.card, width: 1.2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
