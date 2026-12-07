import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Saved articles tab backed by locally persisted bookmarks in [NewsCubit].
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewsCubit, NewsStates>(
      builder: (context, _) {
        final cubit = NewsCubit.get(context);
        final saved = cubit.savedArticles;

        if (saved.isEmpty) {
          return const EmptyState(
            icon: Icons.bookmark_border_rounded,
            message:
                'لا توجد مقالات محفوظة بعد.\nستظهر هنا الأخبار التي تحفظها لقراءتها لاحقاً.',
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: SectionHeader(title: 'المقالات المحفوظة'),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.separated(
                itemCount: saved.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return NewsCard(
                    article: saved[index],
                    sectionLabel: 'المحفوظات',
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
