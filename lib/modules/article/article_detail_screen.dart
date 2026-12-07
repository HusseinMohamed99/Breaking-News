import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/components/launcher.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

/// In-app Press editorial article detail view.
///
/// Renders the chrome, metadata labels, and actions in Arabic RTL while
/// adapting the headline and body text direction to the article's language
/// (RTL for Arabic titles, LTR for English/World titles).
class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({
    super.key,
    required this.article,
    this.sectionLabel,
    this.onShare,
  });

  final Article article;
  final String? sectionLabel;
  final Future<void> Function(String shareText)? onShare;

  /// Builds the share payload: article title + URL.
  static String buildShareText(Article article) {
    final title = article.title?.trim() ?? '';
    final url = article.url?.trim() ?? '';
    if (title.isNotEmpty && url.isNotEmpty) {
      return '$title\n$url';
    }
    return title.isNotEmpty ? title : url;
  }

  NewsCubit? _maybeCubit(BuildContext context) {
    try {
      return BlocProvider.of<NewsCubit>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> _handleShare() async {
    final text = buildShareText(article);
    if (text.isEmpty) return;
    if (onShare != null) {
      await onShare!(text);
      return;
    }
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);
    final cubit = _maybeCubit(context);
    final articleDir = detectArticleTextDirection(article.title);
    final kicker = (sectionLabel != null && sectionLabel!.trim().isNotEmpty)
        ? sectionLabel!.trim()
        : 'أخبار';
    final sourceName = article.source?.name?.trim() ?? '';
    final timeAgo = formatArabicTimeAgo(article.publishedAt);
    final formattedDate = article.publishedAt != null
        ? article.publishedAt!.toLocal().toString().substring(0, 10)
        : '';
    final readTime = formatArabicReadTime(
      title: article.title,
      description: article.description,
      content: article.content,
    );

    final descriptionText = article.description?.trim() ?? '';
    final cleanedContent = cleanArticleContent(article.content);
    final showContent =
        cleanedContent.isNotEmpty && cleanedContent != descriptionText;
    final hasUrl = article.url != null && article.url!.trim().isNotEmpty;

    Widget bookmarkAction() {
      if (cubit == null) return const SizedBox.shrink();
      return BlocBuilder<NewsCubit, NewsStates>(
        bloc: cubit,
        builder: (context, _) {
          final saved = cubit.isSaved(article);
          return IconButton(
            tooltip: saved ? 'إزالة من المحفوظات' : 'حفظ المقال',
            onPressed: () => cubit.toggleBookmark(article),
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: saved ? palette.accent : palette.ink,
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          sourceName.isNotEmpty ? sourceName : 'تفاصيل الخبر',
          style: PressTextStyles.headline(color: palette.ink),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          bookmarkAction(),
          IconButton(
            tooltip: 'مشاركة',
            onPressed: _handleShare,
            icon: Icon(
              Icons.share_outlined,
              color: palette.ink,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArticleImage(
              imageUrl: article.urlToImage,
              width: double.infinity,
              height: 230,
              boxFit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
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
                  ),
                  const SizedBox(height: 12),
                  Directionality(
                    textDirection: articleDir,
                    child: Text(
                      article.title ?? '',
                      style: PressTextStyles.displayHeadline(color: palette.ink),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: palette.rule),
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (sourceName.isNotEmpty)
                          _MetaPill(
                            icon: Icons.newspaper_outlined,
                            label: 'المصدر: $sourceName',
                            palette: palette,
                          ),
                        if (timeAgo.isNotEmpty)
                          _MetaPill(
                            icon: Icons.schedule_rounded,
                            label: formattedDate.isNotEmpty
                                ? '$timeAgo ($formattedDate)'
                                : timeAgo,
                            palette: palette,
                          ),
                        _MetaPill(
                          icon: Icons.menu_book_outlined,
                          label: readTime,
                          palette: palette,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: palette.rule,
                  ),
                  const SizedBox(height: 18),
                  if (descriptionText.isEmpty && !showContent)
                    Text(
                      'اضغط على الزر أدناه لقراءة النص الكامل من المصدر.',
                      style: PressTextStyles.body(color: palette.inkSecondary),
                    )
                  else
                    Directionality(
                      textDirection: articleDir,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (descriptionText.isNotEmpty)
                            Text(
                              descriptionText,
                              style: PressTextStyles.body(color: palette.ink)
                                  .copyWith(
                                fontSize: 16,
                                height: 1.7,
                                fontWeight: FontWeight.w500,
                                fontVariations: const [
                                  FontVariation('wght', 500),
                                ],
                              ),
                            ),
                          if (descriptionText.isNotEmpty && showContent)
                            const SizedBox(height: 14),
                          if (showContent)
                            Text(
                              cleanedContent,
                              style: PressTextStyles.body(
                                color: palette.inkSecondary,
                              ).copyWith(
                                fontSize: 15,
                                height: 1.75,
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (hasUrl) ...[
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          launchURL(Uri.parse(article.url!.trim()));
                        },
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text('قراءة المقال كاملاً'),
                      ),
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final PressPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: palette.accent),
        const SizedBox(width: 5),
        Text(
          label,
          style: PressTextStyles.meta(color: palette.inkSecondary),
        ),
      ],
    );
  }
}
