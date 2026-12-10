import 'package:breaking_news/core/utils/article_sorting.dart';
import 'package:breaking_news/core/utils/reading_stats.dart';
import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Saved articles tab: searchable/sortable bookmarks plus the reading
/// history («قرأتها قبل كده»), both persisted locally in [NewsCubit].
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _searchController = TextEditingController();
  SavedSort _sort = SavedSort.recentlySaved;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return BlocBuilder<NewsCubit, NewsStates>(
      builder: (context, _) {
        final cubit = NewsCubit.get(context);
        final saved = cubit.savedArticles;
        final history = cubit.readingHistory;
        final visibleSaved = sortSavedArticles(
          filterSavedArticles(saved, _searchController.text),
          _sort,
        );

        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: palette.primary,
            backgroundColor: palette.card,
            onRefresh: () async {
              // Bookmarks/history are local; pull-to-refresh simply
              // re-reads the current cubit state into the list.
              setState(() {});
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Text(
                      'المقالات المحفوظة',
                      style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                    ),
                  ),
                ),
                if (history.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                      child: _ReadingStatsCard(
                        stats: computeReadingStats(history),
                      ),
                    ),
                  ),
                if (saved.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 28),
                      child: EmptyState(
                        icon: Icons.bookmark_border_rounded,
                        message:
                            'لا توجد مقالات محفوظة بعد.\nستظهر هنا الأخبار التي تحفظها لقراءتها لاحقاً.',
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: TextFormField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        style: DlwaqtiTextStyles.body(color: palette.ink),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: palette.muted,
                            size: 22,
                          ),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'مسح',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: palette.muted,
                                    size: 20,
                                  ),
                                ),
                          labelText: 'ابحث في المحفوظات',
                          labelStyle:
                              DlwaqtiTextStyles.body(color: palette.muted),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sort in SavedSort.values)
                            _SortPill(
                              label: sort.label,
                              isSelected: _sort == sort,
                              onTap: () => setState(() => _sort = sort),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (visibleSaved.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: EmptyState(
                          icon: Icons.search_off_rounded,
                          message: 'لا توجد محفوظات مطابقة لبحثك.',
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      sliver: SliverList.separated(
                        itemCount: visibleSaved.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return NewsCard(
                            article: visibleSaved[index],
                            sectionLabel: 'المحفوظات',
                          );
                        },
                      ),
                    ),
                ],
                if (history.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'قرأتها قبل كده',
                            style: DlwaqtiTextStyles.sectionTitle(
                              color: palette.ink,
                            ),
                          ),
                          TextButton(
                            onPressed: cubit.clearReadingHistory,
                            child: Text(
                              'مسح السجل',
                              style: DlwaqtiTextStyles.boldLabel(
                                color: palette.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
                    sliver: SliverList.separated(
                      itemCount: history.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final entry = history[index];
                        return NewsCard(
                          article: entry.article,
                          sectionLabel: 'قرأتها قبل كده',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ArticleDetailScreen(
                                  article: entry.article,
                                  sectionLabel: 'قرأتها قبل كده',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ] else
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 110),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SortPill extends StatelessWidget {
  const _SortPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Material(
      color: isSelected ? palette.primary : palette.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? palette.primary : palette.border,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: DlwaqtiTextStyles.boldLabel(
              color: isSelected ? palette.onPrimary : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// «قراءتك» — real counts from the local history: today, total, and
/// consecutive reading days.
class _ReadingStatsCard extends StatelessWidget {
  const _ReadingStatsCard({required this.stats});

  final ReadingStats stats;

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    Widget stat(String value, String label) {
      return Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: DlwaqtiTextStyles.sectionTitle(color: palette.primary),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: DlwaqtiTextStyles.meta(color: palette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border, width: 1.2),
      ),
      child: Row(
        children: [
          stat('${stats.readToday}', 'قريته النهاردة'),
          stat('${stats.totalRead}', 'إجمالي قراءتك'),
          stat('${stats.streakDays}', 'أيام ورا بعض 🔥'),
        ],
      ),
    );
  }
}
