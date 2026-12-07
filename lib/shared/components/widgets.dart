import 'package:breaking_news/shared/components/empty_state.dart';
import 'package:breaking_news/shared/components/error_state.dart';
import 'package:breaking_news/shared/components/hero_card.dart';
import 'package:breaking_news/shared/components/loading_shimmer.dart';
import 'package:breaking_news/shared/components/news_card.dart';
import 'package:breaking_news/shared/components/section_header.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

export 'package:breaking_news/shared/components/article_date.dart';
export 'package:breaking_news/shared/components/article_image.dart';
export 'package:breaking_news/shared/components/category_chip.dart';
export 'package:breaking_news/shared/components/empty_state.dart';
export 'package:breaking_news/shared/components/error_state.dart';
export 'package:breaking_news/shared/components/hero_card.dart';
export 'package:breaking_news/shared/components/loading_shimmer.dart';
export 'package:breaking_news/shared/components/news_card.dart';
export 'package:breaking_news/shared/components/section_header.dart';

/// Builds a category / search article list using the Press design system.
///
/// The carousel is only shown when [list] is not empty. Loading, error
/// (with a retry button) and empty states replace the old endless spinner,
/// and an empty list is never indexed into.
Widget articleBuilder(
  BuildContext context, {
  required List<Article> list,
  bool isSearch = false,
  bool isLoading = false,
  String? error,
  VoidCallback? onRetry,
  Future<void> Function()? onRefresh,
  bool showCarousel = true,
  String? emptyMessage,
  String? sectionLabel,
}) {
  if (error != null) {
    return ErrorState(
      details: error,
      onRetry: onRetry,
    );
  }

  if (list.isEmpty) {
    if (isLoading) {
      return LoadingShimmer(showHero: !isSearch && showCarousel);
    }
    final emptyWidget = EmptyState(
      message: emptyMessage ??
          (isSearch ? 'لا توجد نتائج مطابقة لبحثك.' : 'لا توجد أخبار حالياً.'),
      icon: isSearch ? Icons.search_off_rounded : Icons.article_outlined,
    );
    if (onRefresh == null) return emptyWidget;
    final palette = PressColors.of(context);
    return RefreshIndicator(
      color: palette.accent,
      backgroundColor: palette.surface,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: SizedBox(
            height: constraints.maxHeight,
            child: emptyWidget,
          ),
        ),
      ),
    );
  }

  final scrollView = CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    slivers: [
      if (showCarousel && !isSearch) ...[
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: SectionHeader(title: 'أبرز الأخبار'),
          ),
        ),
        SliverToBoxAdapter(
          child: CarouselSlider.builder(
            options: CarouselOptions(
              height: 320,
              viewportFraction: 0.9,
              autoPlay: list.length > 1,
              enableInfiniteScroll: list.length > 1,
            ),
            itemCount: list.length,
            itemBuilder:
                (BuildContext context, int itemIndex, int pageViewIndex) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: HeroCard(
                  article: list[itemIndex],
                  sectionLabel: sectionLabel,
                ),
              );
            },
          ),
        ),
      ],
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            (showCarousel && !isSearch) ? 20 : 12,
            16,
            12,
          ),
          child: SectionHeader(
            title: isSearch ? 'نتائج البحث' : 'أحدث الأخبار',
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        sliver: SliverList.separated(
          itemCount: list.length,
          itemBuilder: (context, index) => NewsCard(
            article: list[index],
            sectionLabel: sectionLabel,
          ),
          separatorBuilder: (context, index) => const SizedBox(height: 12),
        ),
      ),
    ],
  );

  if (onRefresh == null) return scrollView;
  final palette = PressColors.of(context);
  return RefreshIndicator(
    color: palette.accent,
    backgroundColor: palette.surface,
    onRefresh: onRefresh,
    child: scrollView,
  );
}

/// Backward-compatible wrapper around [NewsCard].
class BuildArticleItem extends StatelessWidget {
  const BuildArticleItem({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) => NewsCard(article: article);
}

/// Backward-compatible wrapper around [HeroCard].
class CarouselSliderItem extends StatelessWidget {
  const CarouselSliderItem({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: HeroCard(article: article),
    );
  }
}
