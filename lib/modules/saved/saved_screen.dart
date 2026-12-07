import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Saved articles tab backed by locally persisted bookmarks in [NewsCubit].
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return BlocBuilder<NewsCubit, NewsStates>(
      builder: (context, _) {
        final cubit = NewsCubit.get(context);
        final saved = cubit.savedArticles;

        return SafeArea(
          bottom: false,
          child: saved.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: Text(
                        'المقالات المحفوظة',
                        style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                      ),
                    ),
                    const Expanded(
                      child: EmptyState(
                        icon: Icons.bookmark_border_rounded,
                        message:
                            'لا توجد مقالات محفوظة بعد.\nستظهر هنا الأخبار التي تحفظها لقراءتها لاحقاً.',
                      ),
                    ),
                  ],
                )
              : CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Text(
                          'المقالات المحفوظة',
                          style:
                              DlwaqtiTextStyles.wordmark(color: palette.ink),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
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
                ),
        );
      },
    );
  }
}
