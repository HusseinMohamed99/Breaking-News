import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/components/launcher.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';

/// Featured RTL-aware editorial hero card with large image, kicker badge,
/// Amiri Bold headline, and source + time-ago metadata.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.article,
    this.kicker = 'عاجل',
    this.onTap,
  });

  final Article article;
  final String kicker;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);
    final meta = formatArticleMeta(
      sourceName: article.source?.name,
      publishedAt: article.publishedAt,
    );

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.rule, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ??
            () {
              final url = article.url;
              if (url != null && url.isNotEmpty) {
                launchURL(Uri.parse(url));
              }
            },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ArticleImage(
              imageUrl: article.urlToImage,
              width: double.infinity,
              height: 164,
              boxFit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      kicker,
                      style: PressTextStyles.meta(color: palette.onAccent),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.title ?? '',
                    textDirection: detectArticleTextDirection(article.title),
                    style: PressTextStyles.headline(color: palette.ink),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      meta,
                      style: PressTextStyles.meta(
                        color: palette.inkSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
