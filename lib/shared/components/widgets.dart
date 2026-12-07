import 'package:breaking_news/shared/components/divider.dart';
import 'package:breaking_news/shared/components/image_shimmer.dart';
import 'package:breaking_news/shared/components/launcher.dart';
import 'package:breaking_news/shared/models/article.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Builds a category / search article list.
///
/// The carousel is only shown when [list] is not empty. Loading, error
/// (with a retry button) and empty states replace the old endless spinner,
/// and an empty list is never indexed into.
Widget articleBuilder(
  BuildContext context, {
  required List<Article> list,
  bool isSearch = false,
  bool isLoading = false,
  String? error,
  VoidCallback? onRetry,
}) {
  if (error != null) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0).r,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48.0,
              color: Colors.red,
            ),
            SizedBox(height: 16.h),
            Text(
              'Something went wrong while loading the news.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 8.h),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 16.h),
            if (onRetry != null)
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }

  if (list.isEmpty) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0).r,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.article_outlined,
              size: 48.0,
            ),
            SizedBox(height: 16.h),
            Text(
              isSearch ? 'No results found.' : 'No articles yet.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  return Column(
    children: [
      CarouselSlider.builder(
        options: CarouselOptions(
          autoPlay: true,
        ),
        itemCount: list.length,
        itemBuilder: (BuildContext context, int itemIndex, int pageViewIndex) {
          return CarouselSliderItem(article: list[itemIndex]);
        },
      ),
      SizedBox(
        height: 10.h,
      ),
      Expanded(
        child: ListView.separated(
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) =>
              BuildArticleItem(article: list[index]),
          itemCount: list.length,
          separatorBuilder: (context, index) => const MyDivider(),
        ),
      ),
    ],
  );
}

/// Shows the article image, or a neutral placeholder when the article has
/// no usable image URL. A null / empty URL is never handed to the network
/// image widget.
class ArticleImage extends StatelessWidget {
  const ArticleImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.boxFit,
  });

  final String? imageUrl;
  final double width;
  final double height;
  final BoxFit? boxFit;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey[300],
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: Colors.grey,
        ),
      );
    }
    return ImageWithShimmer(
      boxFit: boxFit ?? BoxFit.fill,
      imageUrl: url,
      width: width,
      height: height,
    );
  }
}

class BuildArticleItem extends StatelessWidget {
  const BuildArticleItem({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final url = article.url;
        if (url != null && url.isNotEmpty) {
          launchURL(Uri.parse(url));
        }
      },
      child: Card(
        margin: const EdgeInsets.all(10).r,
        elevation: 5,
        child: Row(
          children: [
            Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  10,
                ).r,
              ),
              child: ArticleImage(
                boxFit: BoxFit.fill,
                imageUrl: article.urlToImage,
                width: double.infinity,
                height: 200.h,
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: SizedBox(
                height: 80.h,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        article.title ?? '',
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _formatDate(article.publishedAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) return '';
  // '2023-07-20 16:57:00.000' -> '2023-07-20'.
  return date.toLocal().toString().substring(0, 10);
}

class CarouselSliderItem extends StatelessWidget {
  const CarouselSliderItem({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0).r,
      width: double.infinity,
      height: 300,
      child: ArticleImage(
        boxFit: BoxFit.fill,
        imageUrl: article.urlToImage,
        width: double.infinity,
        height: 200.h,
      ),
    );
  }
}
