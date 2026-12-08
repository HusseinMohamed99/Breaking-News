import 'package:breaking_news/shared/components/image_shimmer.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:flutter/material.dart';

/// Displays an article image or a neutral Dlwaqti placeholder.
///
/// A `null` or empty [imageUrl] is never forwarded to the underlying network
/// image widget.
class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.boxFit = BoxFit.cover,
    this.borderRadius,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit? boxFit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final content = (url == null || url.isEmpty)
        ? ArticleImagePlaceholder(width: width, height: height)
        : ImageWithShimmer(
            boxFit: boxFit ?? BoxFit.cover,
            imageUrl: url,
            width: width,
            height: height,
          );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }
    return content;
  }
}

/// Neutral placeholder shown when an article has no usable image.
class ArticleImagePlaceholder extends StatelessWidget {
  const ArticleImagePlaceholder({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final showLabel = (height ?? 0) >= 110;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            palette.surfaceMuted,
            palette.primary.withValues(alpha: 0.18),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.newspaper_outlined,
            color: palette.primary.withValues(alpha: 0.55),
            size: showLabel ? 40 : 26,
          ),
          if (showLabel) ...[
            const SizedBox(height: 8),
            Text(
              'أخبار دلوقتي',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontVariations: const [FontVariation('wght', 800)],
                color: palette.primary.withValues(alpha: 0.65),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
