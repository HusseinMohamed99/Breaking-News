import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// Descriptor for one circular story ring in [StoriesRingsRow].
class StoryRingItem {
  const StoryRingItem({
    required this.id,
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String id;
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
}

/// Horizontally scrollable row of 66px story rings replacing section tabs and
/// category chips in the Dlwaqti home screen.
class StoriesRingsRow extends StatelessWidget {
  const StoriesRingsRow({
    super.key,
    required this.items,
  });

  final List<StoryRingItem> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) => _StoryRingTile(item: items[index]),
      ),
    );
  }
}

class _StoryRingTile extends StatelessWidget {
  const _StoryRingTile({required this.item});

  final StoryRingItem item;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final selected = item.isSelected;

    final ringDecoration = selected
        ? BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                palette.primary,
                palette.amber,
                palette.breakingRed,
                palette.primary,
              ],
            ),
          )
        : BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.border, width: 1.5),
          );

    return GestureDetector(
      onTap: item.onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: selected ? 1.0 : 0.6,
        child: SizedBox(
          width: 72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 66,
                height: 66,
                padding: EdgeInsets.all(selected ? 3 : 1.5),
                decoration: ringDecoration,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.background,
                  ),
                  padding: const EdgeInsets.all(2.5),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.card,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 25),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (selected
                        ? DlwaqtiTextStyles.boldLabel(color: palette.ink)
                        : DlwaqtiTextStyles.meta(color: palette.muted))
                    .copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
