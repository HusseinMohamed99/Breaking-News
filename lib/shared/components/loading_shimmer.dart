import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Editorial skeleton shimmer shown while an article feed is loading.
class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({
    super.key,
    this.itemCount = 4,
    this.showHero = true,
  });

  final int itemCount;
  final bool showHero;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);

    return Shimmer.fromColors(
      baseColor: palette.surfaceMuted,
      highlightColor: palette.surface,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (showHero) ...[
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 20),
          ],
          for (var i = 0; i < itemCount; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 108,
                  height: 94,
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        color: palette.surfaceMuted,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 14,
                        width: double.infinity,
                        color: palette.surfaceMuted,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 120,
                        color: palette.surfaceMuted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < itemCount - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
