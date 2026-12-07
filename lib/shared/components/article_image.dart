import 'package:breaking_news/shared/components/image_shimmer.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:flutter/material.dart';

/// Displays an article image or a neutral Press placeholder.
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

/// Neutral editorial placeholder shown when an article has no usable image.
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
    final palette = PressColors.of(context);
    return Container(
      width: width,
      height: height,
      color: palette.surfaceMuted,
      alignment: Alignment.center,
      child: Icon(
        Icons.newspaper_outlined,
        color: palette.inkSecondary,
        size: 28,
      ),
    );
  }
}
