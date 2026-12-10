import 'package:breaking_news/core/preferences/followed_topics.dart';
import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «اهتماماتي» — follow topics (preset or your own keywords) and get one
/// personal feed of their latest Arabic headlines. Choices live only on
/// the device.
class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  final TextEditingController _customController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NewsCubit.get(context).loadInterestsFeed();
    });
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<NewsCubit, NewsStates>(
          builder: (context, _) {
            final cubit = NewsCubit.get(context);

            final header = <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Row(
                    children: [
                      Material(
                        color: palette.card,
                        shape: CircleBorder(
                          side: BorderSide(color: palette.border, width: 1.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Padding(
                            padding: const EdgeInsets.all(9),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: palette.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'اهتماماتي ⭐',
                        style: DlwaqtiTextStyles.wordmark(color: palette.ink),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Text(
                    'اختار المواضيع اللي تهمك، وهنجمعلك آخر أخبارها '
                    'هنا في مكان واحد.',
                    style: DlwaqtiTextStyles.label(color: palette.muted),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final topic in presetTopics)
                        _TopicChip(
                          label: '${topic.emoji} ${topic.label}',
                          isSelected: cubit.isFollowingTopic(topic.key),
                          onTap: () => cubit.toggleFollowedTopic(topic.key),
                        ),
                      for (final custom in cubit.customTopics)
                        _TopicChip(
                          label: '⭐ $custom',
                          isSelected: true,
                          onTap: () => cubit.removeCustomTopic(custom),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _customController,
                          textInputAction: TextInputAction.done,
                          style: DlwaqtiTextStyles.body(color: palette.ink),
                          decoration: InputDecoration(
                            hintText: 'ضيف موضوعك… مثال: أسعار الشقق',
                            hintStyle:
                                DlwaqtiTextStyles.body(color: palette.muted),
                            prefixIcon: Icon(
                              Icons.add_rounded,
                              color: palette.muted,
                            ),
                          ),
                          onFieldSubmitted: (value) {
                            cubit.addCustomTopic(value);
                            _customController.clear();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          cubit.addCustomTopic(_customController.text);
                          _customController.clear();
                        },
                        child: const Text('ضيف'),
                      ),
                    ],
                  ),
                ),
              ),
            ];

            if (!cubit.followsAnyTopic) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  ...header,
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.star_border_rounded,
                      message:
                          'لسه ما اخترتش مواضيع.\nاختار موضوع أو اتنين من فوق وآخر أخبارهم هتظهر هنا.',
                    ),
                  ),
                ],
              );
            }

            return articleBuilder(
              context,
              list: cubit.interestsArticles,
              isLoading: cubit.isInterestsLoading,
              error: cubit.interestsError,
              sectionLabel: 'اهتماماتي',
              topSlivers: header,
              onRetry: () => cubit.loadInterestsFeed(forceRefresh: true),
              onRefresh: () => cubit.loadInterestsFeed(forceRefresh: true),
              hasMore: cubit.interestsHasMore,
              isLoadingMore: cubit.isInterestsLoadingMore,
              onLoadMore: () => cubit.loadMoreInterests(),
            );
          },
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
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

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              label,
              style: DlwaqtiTextStyles.boldLabel(
                color: isSelected ? palette.onPrimary : palette.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
