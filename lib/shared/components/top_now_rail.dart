import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Horizontal "Top now" (الأبرز الآن 🔥) rail showing articles 2–4 with
/// large amber-stroked numerals, Cairo Black headlines, and muted meta.
class TopNowRail extends StatelessWidget {
  const TopNowRail({
    super.key,
    required this.articles,
    this.sectionLabel,
    this.onSeeAll,
  });

  final List<Article> articles;
  final String? sectionLabel;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const SizedBox.shrink();
    final palette = DlwaqtiColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الأبرز الآن 🔥',
                style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
              ),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: Text(
                    'عرض الكل',
                    style: DlwaqtiTextStyles.boldLabel(color: palette.primary),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 174,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: articles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _TopNowCard(
              rank: index + 1,
              article: articles[index],
              sectionLabel: sectionLabel,
            ),
          ),
        ),
      ],
    );
  }
}

class _TopNowCard extends StatelessWidget {
  const _TopNowCard({
    required this.rank,
    required this.article,
    this.sectionLabel,
  });

  final int rank;
  final Article article;
  final String? sectionLabel;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final meta = formatArticleMeta(
      sourceName: article.source?.name,
      publishedAt: article.publishedAt,
    );

    return Container(
      width: 196,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border, width: 1.5),
        boxShadow: palette.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ArticleDetailScreen(
                  article: article,
                  sectionLabel: sectionLabel,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$rank',
                  style: TextStyle(
                    fontFamily: DlwaqtiTextStyles.fontFamily,
                    fontSize: 34,
                    height: 1.0,
                    fontWeight: FontWeight.w900,
                    fontVariations: const [FontVariation('wght', 900)],
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 1.8
                      ..color = palette.amber,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    article.title ?? '',
                    textDirection: detectArticleTextDirection(article.title),
                    style: DlwaqtiTextStyles.railTitle(color: palette.ink),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    meta,
                    style: DlwaqtiTextStyles.meta(color: palette.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
