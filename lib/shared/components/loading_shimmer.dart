import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Which real layout a [LoadingShimmer] skeleton mirrors.
enum ShimmerVariant {
  /// Home sections (Egypt / Arab World / World): hero + top-now rail +
  /// latest list.
  feed,

  /// Search results: section title + article cards.
  search,

  /// Saved articles: title + article cards.
  saved,

  /// Article detail: header image + headline + summary + body.
  article,
}

/// Dlwaqti skeleton shimmer that mirrors the real layout of each screen so
/// content does not jump when it arrives. Always tied to a genuine loading
/// state — never shown on a timer.
class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({
    super.key,
    this.itemCount = 4,
    this.showHero = true,
    this.variant = ShimmerVariant.feed,
  });

  final int itemCount;
  final bool showHero;
  final ShimmerVariant variant;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Shimmer.fromColors(
      baseColor: palette.surfaceMuted,
      highlightColor: palette.brightness == Brightness.dark
          ? palette.border
          : palette.card,
      direction: ShimmerDirection.rtl,
      child: switch (variant) {
        ShimmerVariant.feed => _FeedSkeleton(
            itemCount: itemCount,
            showHero: showHero,
          ),
        ShimmerVariant.search => _CardListSkeleton(itemCount: itemCount),
        ShimmerVariant.saved => _CardListSkeleton(itemCount: itemCount),
        ShimmerVariant.article => const _ArticleSkeleton(),
      },
    );
  }
}

/// Article-detail skeleton: 280px header image, kicker pill, headline,
/// source row, summary box, body lines, and action buttons.
class ArticleDetailShimmer extends StatelessWidget {
  const ArticleDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingShimmer(variant: ShimmerVariant.article);
  }
}

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton({required this.itemCount, required this.showHero});

  final int itemCount;
  final bool showHero;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        if (showHero) ...[
          const _HeroSkeleton(),
          const SizedBox(height: 22),
          const _RailSkeleton(),
          const SizedBox(height: 22),
        ],
        const _SectionTitleSkeleton(),
        const SizedBox(height: 12),
        for (var i = 0; i < itemCount; i++) ...[
          const _NewsCardSkeleton(),
          if (i < itemCount - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _CardListSkeleton extends StatelessWidget {
  const _CardListSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        const _SectionTitleSkeleton(),
        const SizedBox(height: 12),
        for (var i = 0; i < itemCount; i++) ...[
          const _NewsCardSkeleton(),
          if (i < itemCount - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ArticleSkeleton extends StatelessWidget {
  const _ArticleSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        Container(
          height: 280,
          decoration: BoxDecoration(
            color: palette.surfaceMuted,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(30),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: _SkeletonBlock(width: 84, height: 24, radius: 999),
              ),
              const SizedBox(height: 14),
              const _SkeletonBlock(height: 30, radius: 10),
              const SizedBox(height: 10),
              const _SkeletonBlock(height: 30, radius: 10),
              const SizedBox(height: 10),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: _SkeletonBlock(width: 180, height: 30, radius: 10),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  _SkeletonBlock(width: 28, height: 28, radius: 999),
                  SizedBox(width: 8),
                  _SkeletonBlock(width: 130, height: 14, radius: 7),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child:
                          _SkeletonBlock(width: 110, height: 14, radius: 7),
                    ),
                    SizedBox(height: 12),
                    _SkeletonBlock(height: 14, radius: 7),
                    SizedBox(height: 8),
                    _SkeletonBlock(height: 14, radius: 7),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              for (var i = 0; i < 5; i++) ...[
                const _SkeletonBlock(height: 15, radius: 7),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),
              const Row(
                children: [
                  _SkeletonBlock(width: 150, height: 44, radius: 999),
                  SizedBox(width: 10),
                  _SkeletonBlock(width: 96, height: 44, radius: 999),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mirrors the hero card: 272px tall, radius 28, amber tag, headline + meta
/// anchored to the bottom.
class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Container(
      height: 272,
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          const PositionedDirectional(
            top: 14,
            start: 14,
            child: _SkeletonBlock(width: 76, height: 26, radius: 999),
          ),
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: palette.card.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: palette.card.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 150,
                    height: 12,
                    decoration: BoxDecoration(
                      color: palette.card.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mirrors the «الأبرز الآن» rail: title row + 196x174 horizontal cards.
class _RailSkeleton extends StatelessWidget {
  const _RailSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitleSkeleton(),
        const SizedBox(height: 10),
        SizedBox(
          height: 174,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => Container(
              width: 196,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: palette.border, width: 1.5),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBlock(width: 30, height: 34, radius: 8),
                  SizedBox(height: 12),
                  _SkeletonBlock(height: 15, radius: 7),
                  SizedBox(height: 8),
                  _SkeletonBlock(height: 15, radius: 7),
                  SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _SkeletonBlock(width: 110, height: 15, radius: 7),
                  ),
                  Spacer(),
                  _SkeletonBlock(width: 120, height: 12, radius: 6),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitleSkeleton extends StatelessWidget {
  const _SectionTitleSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: AlignmentDirectional.centerStart,
      child: _SkeletonBlock(width: 140, height: 24, radius: 8),
    );
  }
}

/// Mirrors the news card: radius 22 card, 78px thumbnail, headline lines, and
/// source meta row.
class _NewsCardSkeleton extends StatelessWidget {
  const _NewsCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border, width: 1.5),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SkeletonBlock(width: 78, height: 78, radius: 16),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBlock(height: 15, radius: 7),
                SizedBox(height: 8),
                _SkeletonBlock(height: 15, radius: 7),
                SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _SkeletonBlock(width: 120, height: 15, radius: 7),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    _SkeletonBlock(width: 21, height: 21, radius: 999),
                    SizedBox(width: 6),
                    _SkeletonBlock(width: 110, height: 12, radius: 6),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    this.width,
    required this.height,
    required this.radius,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
