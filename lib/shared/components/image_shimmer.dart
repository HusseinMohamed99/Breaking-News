import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Network image with a Press-themed shimmer placeholder and neutral fallback.
class ImageWithShimmer extends StatelessWidget {
  const ImageWithShimmer({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.boxFit,
  });

  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit? boxFit;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);
    return CachedNetworkImage(
      imageUrl: imageUrl,
      height: height,
      width: width,
      fit: boxFit ?? BoxFit.cover,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: palette.surfaceMuted,
        highlightColor: palette.surface,
        child: Container(
          width: width,
          height: height,
          color: palette.surfaceMuted,
        ),
      ),
      errorWidget: (_, __, ___) => ArticleImagePlaceholder(
        width: width,
        height: height,
      ),
    );
  }
}
