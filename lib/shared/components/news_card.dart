import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Compact RTL-aware editorial article card with thumbnail, title, meta,
/// and optional bookmark toggle.
class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.article,
    this.sectionLabel,
    this.onTap,
  });

  final Article article;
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
    final palette = PressColors.of(context);
    final cubit = _maybeCubit(context);
    final meta = formatArticleMeta(
      sourceName: article.source?.name,
      publishedAt: article.publishedAt,
    );

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.rule, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ??
            () {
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
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArticleImage(
                imageUrl: article.urlToImage,
                width: 108,
                height: 98,
                boxFit: BoxFit.cover,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 98,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        article.title ?? '',
                        textDirection:
                            detectArticleTextDirection(article.title),
                        style: PressTextStyles.title(color: palette.ink),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: meta.isNotEmpty
                                ? Text(
                                    meta,
                                    style: PressTextStyles.meta(
                                      color: palette.inkSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : const SizedBox.shrink(),
                          ),
                          if (cubit != null)
                            BlocBuilder<NewsCubit, NewsStates>(
                              bloc: cubit,
                              builder: (context, _) {
                                final saved = cubit.isSaved(article);
                                return InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => cubit.toggleBookmark(article),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      saved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      size: 20,
                                      color: saved
                                          ? palette.accent
                                          : palette.inkSecondary,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
