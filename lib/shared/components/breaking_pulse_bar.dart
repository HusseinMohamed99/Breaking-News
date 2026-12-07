import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/article_date.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Dark ink pill displaying an animated pulsing red dot, amber "عاجل:", and
/// the current section's latest headline truncated to one line.
class BreakingPulseBar extends StatefulWidget {
  const BreakingPulseBar({
    super.key,
    required this.article,
    this.sectionLabel,
    this.onTap,
  });

  final Article article;
  final String? sectionLabel;
  final VoidCallback? onTap;

  @override
  State<BreakingPulseBar> createState() => _BreakingPulseBarState();
}

class _BreakingPulseBarState extends State<BreakingPulseBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final headline = widget.article.title?.trim() ?? '';

    return Material(
      color: palette.floatingBar,
      shape: StadiumBorder(
        side: BorderSide(
          color: palette.brightness == Brightness.dark
              ? palette.border
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap ??
            () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ArticleDetailScreen(
                    article: widget.article,
                    sectionLabel: widget.sectionLabel,
                  ),
                ),
              );
            },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final scale = 0.85 + (_pulseController.value * 0.3);
                  final alpha = 0.55 + (_pulseController.value * 0.45);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: palette.breakingRed.withValues(alpha: alpha),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: palette.breakingRed.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Text(
                'عاجل:',
                style: DlwaqtiTextStyles.boldLabel(color: palette.amber),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  headline,
                  textDirection: detectArticleTextDirection(headline),
                  style: DlwaqtiTextStyles.label(color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
