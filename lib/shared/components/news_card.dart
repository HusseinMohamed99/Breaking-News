import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/components/source_avatar.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Dlwaqti article card (radius 22, 1.5px border, soft shadow) with 78px
/// rounded thumbnail, Cairo Black headline, and 21px source initial avatar.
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
    final palette = DlwaqtiColors.of(context);
    final cubit = _maybeCubit(context);
    final sourceName = article.source?.name?.trim() ?? '';
    final timeAgo = formatArabicTimeAgo(article.publishedAt);
    final meta = formatArticleMeta(
      sourceName: sourceName,
      publishedAt: article.publishedAt,
    );

    return Container(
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
                  width: 78,
                  height: 78,
                  boxFit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        article.title ?? '',
                        textDirection:
                            detectArticleTextDirection(article.title),
                        style: DlwaqtiTextStyles.cardTitle(color: palette.ink),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (sourceName.isNotEmpty) ...[
                            SourceAvatar(sourceName: sourceName),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              meta.isNotEmpty ? meta : timeAgo,
                              style:
                                  DlwaqtiTextStyles.meta(color: palette.muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (cubit != null)
                            BlocBuilder<NewsCubit, NewsStates>(
                              bloc: cubit,
                              builder: (context, _) {
                                final saved = cubit.isSaved(article);
                                return InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => cubit.toggleBookmark(article),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      saved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      size: 20,
                                      color: saved
                                          ? palette.primary
                                          : palette.muted,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
