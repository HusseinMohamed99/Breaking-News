import 'package:breaking_news/core/utils/article_feed_quality.dart';
import 'package:breaking_news/core/utils/article_sorting.dart';
import 'package:breaking_news/shared/components/news_card.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/components/launcher.dart';
import 'package:breaking_news/shared/components/source_avatar.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

/// Dlwaqti in-app article detail view.
///
/// Features a full-bleed header image with 30px bottom radius and glass
/// circular back button, teal kicker pill, Cairo Black 27px headline, source
/// avatar row, optional dashed amber summary box (hidden when description is
/// empty), directional article body (height 2.0), and teal/outlined pill CTAs.
class ArticleDetailScreen extends StatefulWidget {
  const ArticleDetailScreen({
    super.key,
    required this.article,
    this.sectionLabel,
    this.onShare,
  });

  final Article article;
  final String? sectionLabel;
  final Future<void> Function(String shareText)? onShare;

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  double _readingProgress = 0;

  Article get article => widget.article;
  String? get sectionLabel => widget.sectionLabel;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateReadingProgress);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeCubit(context)?.recordArticleRead(article);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateReadingProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateReadingProgress() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final progress =
        max <= 0 ? 0.0 : (_scrollController.offset / max).clamp(0.0, 1.0);
    if ((progress - _readingProgress).abs() > 0.005) {
      setState(() => _readingProgress = progress);
    }
  }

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
    if (widget.onShare != null) {
      await widget.onShare!(text);
      return;
    }
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _maybeCubit(context);
    if (cubit == null) {
      return _buildContent(context, null, ArticleFontScale.defaultScale);
    }
    return BlocBuilder<NewsCubit, NewsStates>(
      bloc: cubit,
      builder: (context, _) =>
          _buildContent(context, cubit, cubit.articleFontScale),
    );
  }

  Widget _buildContent(
    BuildContext context,
    NewsCubit? cubit,
    double fontScale,
  ) {
    final palette = DlwaqtiColors.of(context);
    final articleDir = detectArticleTextDirection(article.title);
    final kicker = (sectionLabel != null && sectionLabel!.trim().isNotEmpty)
        ? sectionLabel!.trim()
        : 'أخبار';
    final sourceName = article.source?.name?.trim() ?? '';
    final timeAgo = formatArabicTimeAgo(article.publishedAt);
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
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(30),
                      ),
                      child: ArticleImage(
                        imageUrl: article.urlToImage,
                        width: double.infinity,
                        height: 280,
                        boxFit: BoxFit.cover,
                      ),
                    ),
                    if (cubit != null)
                      PositionedDirectional(
                        top: topPadding + 10,
                        end: 16,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _GlassCircleButton(
                              tooltip: 'تصغير الخط',
                              icon: Icons.text_decrease_rounded,
                              onTap: () => cubit.setArticleFontScale(
                                ArticleFontScale.stepDown(fontScale),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _GlassCircleButton(
                              tooltip: 'تكبير الخط',
                              icon: Icons.text_increase_rounded,
                              onTap: () => cubit.setArticleFontScale(
                                ArticleFontScale.stepUp(fontScale),
                              ),
                            ),
                          ],
                        ),
                      ),
                    PositionedDirectional(
                      top: topPadding + 10,
                      start: 16,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.42),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            kicker,
                            style: DlwaqtiTextStyles.boldLabel(
                              color: palette.primary,
                            ).copyWith(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Directionality(
                        textDirection: articleDir,
                        child: Text(
                          article.title ?? '',
                          style: DlwaqtiTextStyles.articleDetailTitle(
                            color: palette.ink,
                          ).copyWith(fontSize: 27 * fontScale),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (sourceName.isNotEmpty) ...[
                            SourceAvatar(sourceName: sourceName),
                            Text(
                              sourceName,
                              style: DlwaqtiTextStyles.boldLabel(
                                  color: palette.ink),
                            ),
                          ],
                          if (timeAgo.isNotEmpty)
                            Text(
                              sourceName.isNotEmpty ? '• $timeAgo' : timeAgo,
                              style:
                                  DlwaqtiTextStyles.meta(color: palette.muted),
                            ),
                          Text(
                            '• $readTime',
                            style: DlwaqtiTextStyles.meta(color: palette.muted),
                          ),
                        ],
                      ),
                      if (descriptionText.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _SummaryBox(
                          description: descriptionText,
                          textDirection: articleDir,
                          fontScale: fontScale,
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (!showContent && descriptionText.isEmpty)
                        Text(
                          'اضغط على الزر أدناه لقراءة النص الكامل من المصدر.',
                          style: DlwaqtiTextStyles.articleBody(
                            color: palette.muted,
                          ).copyWith(fontSize: 16.5 * fontScale),
                        )
                      else if (showContent)
                        Directionality(
                          textDirection: articleDir,
                          child: SelectableText(
                            cleanedContent,
                            style: DlwaqtiTextStyles.articleBody(
                              color: palette.ink,
                            ).copyWith(fontSize: 16.5 * fontScale),
                          ),
                        ),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (hasUrl)
                            ElevatedButton.icon(
                              onPressed: () {
                                launchURL(Uri.parse(article.url!.trim()));
                              },
                              icon: const Icon(
                                Icons.open_in_new_rounded,
                                size: 18,
                              ),
                              label: const Text('قراءة المقال كاملاً'),
                            ),
                          if (cubit != null)
                            BlocBuilder<NewsCubit, NewsStates>(
                              bloc: cubit,
                              builder: (context, _) {
                                final saved = cubit.isSaved(article);
                                return OutlinedButton.icon(
                                  onPressed: () =>
                                      cubit.toggleBookmark(article),
                                  icon: Icon(
                                    saved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 18,
                                    color:
                                        saved ? palette.primary : palette.ink,
                                  ),
                                  label: Text(saved ? 'محفوظ' : 'حفظ'),
                                );
                              },
                            ),
                          OutlinedButton.icon(
                            onPressed: _handleShare,
                            icon: Icon(
                              Icons.share_outlined,
                              size: 18,
                              color: palette.ink,
                            ),
                            label: const Text('مشاركة'),
                          ),
                          if (hasUrl)
                            OutlinedButton.icon(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(
                                    text: article.url!.trim(),
                                  ),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('اتنسخ رابط المقال ✅'),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.link_rounded,
                                size: 18,
                                color: palette.ink,
                              ),
                              label: const Text('نسخ الرابط'),
                            ),
                        ],
                      ),
                      if (cubit != null) ...[
                        const SizedBox(height: 30),
                        _RelatedArticles(
                          article: article,
                          pool: cubit.relatedPool,
                          sectionLabel: sectionLabel,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: LinearProgressIndicator(
                value: _readingProgress,
                minHeight: 3.5,
                color: palette.amber,
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary box with dashed amber border (radius 18) and "الخلاصة في سطرين" tag.
class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.description,
    required this.textDirection,
    this.fontScale = 1.0,
  });

  final String description;
  final TextDirection textDirection;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return CustomPaint(
      painter: _DashedRoundedRectPainter(
        color: palette.amber,
        radius: 18,
        strokeWidth: 1.5,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.amber.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'الخلاصة في سطرين',
              style: DlwaqtiTextStyles.boldLabel(color: palette.amber),
            ),
            const SizedBox(height: 8),
            Directionality(
              textDirection: textDirection,
              child: Text(
                description,
                style: DlwaqtiTextStyles.body(color: palette.ink).copyWith(
                  fontSize: 15 * fontScale,
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 7.0;
    const dashGap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Glass circular header button matching the article back button.
class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.42),
        shape: CircleBorder(
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// «اقرأ كمان» — related stories picked from articles already loaded in
/// the app (same source first). Hidden entirely when nothing real is
/// available, so it never invents content.
class _RelatedArticles extends StatelessWidget {
  const _RelatedArticles({
    required this.article,
    required this.pool,
    required this.sectionLabel,
  });

  final Article article;
  final List<Article> pool;
  final String? sectionLabel;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final related = relatedArticles(article, pool);
    if (related.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'اقرأ كمان 👀',
          style: DlwaqtiTextStyles.sectionTitle(color: palette.ink),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < related.length; i++) ...[
          NewsCard(article: related[i], sectionLabel: sectionLabel),
          if (i != related.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}
