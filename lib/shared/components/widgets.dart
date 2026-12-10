import 'package:breaking_news/shared/components/empty_state.dart';
import 'package:breaking_news/shared/components/error_state.dart';
import 'package:breaking_news/shared/components/hero_card.dart';
import 'package:breaking_news/shared/components/loading_shimmer.dart';
import 'package:breaking_news/shared/components/news_card.dart';
import 'package:breaking_news/shared/components/top_now_rail.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

export 'package:breaking_news/shared/components/article_date.dart';
export 'package:breaking_news/shared/components/article_image.dart';
export 'package:breaking_news/shared/components/breaking_pulse_bar.dart';
export 'package:breaking_news/shared/components/empty_state.dart';
export 'package:breaking_news/shared/components/error_state.dart';
export 'package:breaking_news/shared/components/hero_card.dart';
export 'package:breaking_news/shared/components/loading_shimmer.dart';
export 'package:breaking_news/shared/components/news_card.dart';
export 'package:breaking_news/shared/components/source_avatar.dart';
export 'package:breaking_news/shared/components/stories_rings_row.dart';
export 'package:breaking_news/shared/components/top_now_rail.dart';

/// Builds a feed or search list in the Dlwaqti design system.
///
/// When [showHeroAndRail] is `true` and [list] is non-empty:
/// - Article 0 renders in [HeroCard]
/// - Articles 1..3 (when present) render in [TopNowRail]
/// - Remaining articles (or all articles when `list.length <= 4`) render in
///   the Latest list below `"أحدث الأخبار"`.
Widget articleBuilder(
  BuildContext context, {
  required List<Article> list,
  bool isSearch = false,
  bool isLoading = false,
  String? error,
  VoidCallback? onRetry,
  Future<void> Function()? onRefresh,
  bool showHeroAndRail = true,
  String? emptyMessage,
  String? sectionLabel,
  List<Widget> topSlivers = const <Widget>[],
  bool hasMore = false,
  bool isLoadingMore = false,
  VoidCallback? onLoadMore,
}) {
  final palette = DlwaqtiColors.of(context);

  if (error != null) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        ...topSlivers,
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorState(
            details: error,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }

  if (list.isEmpty) {
    if (isLoading) {
      final variant = isSearch ? ShimmerVariant.search : ShimmerVariant.feed;
      final skeleton = LoadingShimmer(
        showHero: !isSearch && showHeroAndRail,
        variant: variant,
      );
      if (topSlivers.isEmpty) {
        return skeleton;
      }
      return CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          ...topSlivers,
          SliverFillRemaining(
            child: skeleton,
          ),
        ],
      );
    }

    final emptyWidget = EmptyState(
      message: emptyMessage ??
          (isSearch ? 'لا توجد نتائج مطابقة لبحثك.' : 'لا توجد أخبار حالياً.'),
      icon: isSearch ? Icons.search_off_rounded : Icons.article_outlined,
    );

    final emptyScroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        ...topSlivers,
        SliverFillRemaining(
          hasScrollBody: false,
          child: emptyWidget,
        ),
      ],
    );

    if (onRefresh == null) return emptyScroll;
    return RefreshIndicator(
      color: palette.primary,
      backgroundColor: palette.card,
      onRefresh: onRefresh,
      child: emptyScroll,
    );
  }

  final useEditorial = showHeroAndRail && !isSearch;
  final topNowArticles = useEditorial && list.length > 1
      ? list.skip(1).take(3).toList()
      : <Article>[];
  final latestArticles =
      useEditorial && list.length > 4 ? list.sublist(4) : list;
  final latestHeaderKey = GlobalKey();

  void scrollToLatest() {
    final targetContext = latestHeaderKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  final scrollView = CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    slivers: [
      ...topSlivers,
      if (isLoading)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 4,
                color: palette.primary,
                backgroundColor: palette.surfaceMuted,
              ),
            ),
          ),
        ),
      if (useEditorial) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: HeroCard(
              article: list.first,
              sectionLabel: sectionLabel,
            ),
          ),
        ),
        if (topNowArticles.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 22),
              child: TopNowRail(
                articles: topNowArticles,
                sectionLabel: sectionLabel,
                onSeeAll: scrollToLatest,
              ),
            ),
          ),
      ],
      SliverToBoxAdapter(
        child: Padding(
          key: latestHeaderKey,
          padding: EdgeInsets.fromLTRB(
            16,
            useEditorial ? 22 : 12,
            16,
            12,
          ),
          child: Text(
            isSearch ? 'نتائج البحث' : 'أحدث الأخبار',
            style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, hasMore ? 16 : 110),
        sliver: SliverList.separated(
          itemCount: latestArticles.length,
          itemBuilder: (context, index) => NewsCard(
            article: latestArticles[index],
            sectionLabel: sectionLabel,
          ),
          separatorBuilder: (context, index) => const SizedBox(height: 12),
        ),
      ),
      if (hasMore)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
            child: OutlinedButton.icon(
              onPressed: isLoadingMore ? null : onLoadMore,
              icon: isLoadingMore
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Icon(Icons.expand_more_rounded, size: 20),
              label: Text(
                isLoadingMore ? 'بنحمّل أخبار أقدم…' : 'حمّل أخبار أقدم',
              ),
            ),
          ),
        ),
    ],
  );

  if (onRefresh == null) return scrollView;
  return RefreshIndicator(
    color: palette.primary,
    backgroundColor: palette.card,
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
  Widget build(BuildContext context) => HeroCard(article: article);
}
