import 'package:breaking_news/shared/components/article_image.dart';
import 'package:breaking_news/shared/components/loading_shimmer.dart';
import 'package:breaking_news/shared/styles/dlwaqti_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  Widget wrap(Widget child, {Size size = const Size(360, 690)}) {
    return MaterialApp(
      theme: DlwaqtiTheme.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    );
  }

  for (final variant in ShimmerVariant.values) {
    testWidgets('LoadingShimmer $variant renders without overflow',
        (tester) async {
      await tester.pumpWidget(
        wrap(LoadingShimmer(variant: variant)),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(Shimmer), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LoadingShimmer $variant fits a 320px wide phone',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LoadingShimmer(variant: variant),
          size: const Size(320, 640),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ArticleDetailShimmer renders the article skeleton',
      (tester) async {
    await tester.pumpWidget(wrap(const ArticleDetailShimmer()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(Shimmer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ArticleImagePlaceholder shows the branded fallback',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ArticleImagePlaceholder(width: 320, height: 200),
      ),
    );

    expect(find.byIcon(Icons.newspaper_outlined), findsOneWidget);
    expect(find.text('أخبار دلوقتي'), findsOneWidget);
  });

  testWidgets('ArticleImage with no URL never shows a broken image',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ArticleImage(imageUrl: null, width: 78, height: 78),
      ),
    );

    expect(find.byType(ArticleImagePlaceholder), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
