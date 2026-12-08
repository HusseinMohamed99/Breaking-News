import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Network image with a Dlwaqti-themed shimmer placeholder, a soft fade-in,
/// and a graceful branded fallback — never a broken or empty image state.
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
    final palette = DlwaqtiColors.of(context);
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width != null && width!.isFinite)
        ? (width! * devicePixelRatio).round()
        : null;

    return CachedNetworkImage(
      imageUrl: imageUrl,
      height: height,
      width: width,
      fit: boxFit ?? BoxFit.cover,
      memCacheWidth: cacheWidth,
      fadeInDuration: const Duration(milliseconds: 350),
      fadeOutDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: palette.surfaceMuted,
        highlightColor: palette.brightness == Brightness.dark
            ? palette.border
            : palette.card,
        direction: ShimmerDirection.rtl,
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
