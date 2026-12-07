import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';

/// RTL-aware Press category chip: red filled when selected, outlined otherwise.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = PressColors.of(context);

    return Material(
      color: isSelected ? palette.accent : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? palette.accent : palette.rule,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: PressTextStyles.label(
              color: isSelected ? palette.onAccent : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}
