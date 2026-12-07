import 'package:breaking_news/shared/components/empty_state.dart';
import 'package:flutter/material.dart';

/// Saved articles shell tab (bookmark storage arrives in a later step).
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.bookmark_border_rounded,
      message: 'لا توجد مقالات محفوظة بعد.\nستظهر هنا الأخبار التي تحفظها لقراءتها لاحقاً.',
    );
  }
}
