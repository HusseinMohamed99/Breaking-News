import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full-bleed Dlwaqti hero card (radius 28, height 272) with bottom gradient
/// scrim, amber "أهم خبر" tag, glass bookmark button, and Cairo Black title.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.article,
    this.kicker = 'أهم خبر',
    this.sectionLabel,
    this.onTap,
  });

  final Article article;
  final String kicker;
  final String? sectionLabel;
  final VoidCallback? onTap;

  NewsCubit? _maybeCubit(BuildContext context) {
    try {
      return BlocProvider.of<NewsCubit>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final cubit = _maybeCubit(context);
    final sourceAndTime = formatArticleMeta(
      sourceName: article.source?.name,
      publishedAt: article.publishedAt,
    );
    final readTime = formatArabicReadTime(
      title: article.title,
      description: article.description,
      content: article.content,
    );
    final metaLine = sourceAndTime.isNotEmpty
        ? '$sourceAndTime • $readTime'
        : readTime;

    return Container(
      height: 272,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.border, width: 1.5),
        boxShadow: palette.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: palette.card,
        child: InkWell(
          onTap: onTap ??
              () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ArticleDetailScreen(
                      article: article,
                      sectionLabel: sectionLabel ?? kicker,
                    ),
                  ),
                );
              },
          child: Stack(
            fit: StackFit.expand,
            children: [
              ArticleImage(
                imageUrl: article.urlToImage,
                width: double.infinity,
                height: 272,
                boxFit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.12),
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.88),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 14,
                start: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.amber,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    kicker,
                    style: DlwaqtiTextStyles.boldLabel(
                      color: DlwaqtiColors.lightInk,
                    ).copyWith(fontSize: 12),
                  ),
                ),
              ),
              if (cubit != null)
                PositionedDirectional(
                  top: 14,
                  end: 14,
                  child: BlocBuilder<NewsCubit, NewsStates>(
                    bloc: cubit,
                    builder: (context, _) {
                      final saved = cubit.isSaved(article);
                      return Material(
                        color: Colors.black.withValues(alpha: 0.42),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => cubit.toggleBookmark(article),
                          child: Padding(
                            padding: const EdgeInsets.all(9),
                            child: Icon(
                              saved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 20,
                              color: saved ? palette.amber : Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      article.title ?? '',
                      textDirection: detectArticleTextDirection(article.title),
                      style: DlwaqtiTextStyles.heroHeadline(
                        color: Colors.white,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      metaLine,
                      style: DlwaqtiTextStyles.meta(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
