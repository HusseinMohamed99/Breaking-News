import 'package:breaking_news/modules/home/home_discovery_screen.dart';
import 'package:breaking_news/modules/saved/saved_screen.dart';
import 'package:breaking_news/modules/search/search_screen.dart';
import 'package:breaking_news/modules/settings/settings_screen.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/dlwaqti_colors.dart';
import 'package:breaking_news/shared/styles/dlwaqti_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) => {},
      builder: (context, state) {
        final cubit = NewsCubit.get(context);

        return Scaffold(
          extendBody: true,
          body: switch (cubit.currentIndex) {
            0 => HomeDiscoveryScreen(cubit: cubit),
            1 => const SearchScreen(showAppBar: false),
            2 => const SavedScreen(),
            _ => const SettingsScreen(),
          },
          bottomNavigationBar: _FloatingNavPill(
            currentIndex: cubit.currentIndex,
            onTap: cubit.changeBottomNavBar,
          ),
        );
      },
    );
  }
}

class _FloatingNavPill extends StatelessWidget {
  const _FloatingNavPill({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: Icons.home_rounded, label: 'الرئيسية'),
    (icon: Icons.search_rounded, label: 'بحث'),
    (icon: Icons.bookmark_rounded, label: 'المحفوظات'),
    (icon: Icons.settings_rounded, label: 'الإعدادات'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = DlwaqtiColors.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        0,
        22,
        bottomInset > 16 ? bottomInset : 16,
      ),
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: palette.floatingBar,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: palette.brightness == Brightness.dark
                ? palette.border
                : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final active = currentIndex == index;
            final itemColor =
                active ? palette.amber : Colors.white.withValues(alpha: 0.55);

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onTap(index),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, size: 22, color: itemColor),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: DlwaqtiTextStyles.meta(color: itemColor).copyWith(
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        fontVariations: [
                          FontVariation('wght', active ? 800 : 600),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
