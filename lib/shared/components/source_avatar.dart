import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';

/// 21px deterministic colored circle showing the first character of a source.
class SourceAvatar extends StatelessWidget {
  const SourceAvatar({
    super.key,
    required this.sourceName,
    this.size = 21,
  });

  final String sourceName;
  final double size;

  String get _initial {
    final trimmed = sourceName.trim();
    if (trimmed.isEmpty) return 'أ';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = DlwaqtiColors.sourceAvatarColor(sourceName);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: DlwaqtiTextStyles.meta(color: Colors.white).copyWith(
          fontSize: size * 0.52,
          height: 1.0,
          fontWeight: FontWeight.w800,
          fontVariations: const [FontVariation('wght', 800)],
        ),
      ),
    );
  }
}
