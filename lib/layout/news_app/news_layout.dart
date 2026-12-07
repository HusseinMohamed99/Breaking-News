import 'package:breaking_news/modules/home/home_discovery_screen.dart';
import 'package:breaking_news/modules/saved/saved_screen.dart';
import 'package:breaking_news/modules/search/search_screen.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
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
        final palette = PressColors.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'أخبار عاجلة',
                  style: PressTextStyles.headline(color: palette.ink),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'تبديل المظهر',
                onPressed: () {
                  NewsCubit.get(context).changeAppMode();
                },
                icon: Icon(
                  cubit.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 24,
                  color: palette.ink,
                ),
              ),
            ],
          ),
          body: switch (cubit.currentIndex) {
            0 => HomeDiscoveryScreen(cubit: cubit),
            1 => const SearchScreen(showAppBar: false),
            _ => const SavedScreen(),
          },
          bottomNavigationBar: BottomNavigationBar(
            items: cubit.bottomItems,
            currentIndex: cubit.currentIndex,
            onTap: cubit.changeBottomNavBar,
          ),
        );
      },
    );
  }
}
