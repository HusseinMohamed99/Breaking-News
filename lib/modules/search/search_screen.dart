import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/styles/press_colors.dart';
import 'package:breaking_news/shared/styles/press_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = NewsCubit.get(context);
        final palette = PressColors.of(context);

        final body = Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextFormField(
                controller: searchController,
                keyboardType: TextInputType.text,
                style: PressTextStyles.body(color: palette.ink),
                onChanged: (value) {
                  cubit.getSearch(value);
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال كلمة للبحث';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search,
                    color: palette.inkSecondary,
                    size: 22,
                  ),
                  labelText: 'ابحث عن الأخبار',
                  labelStyle: PressTextStyles.body(
                    color: palette.inkSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: articleBuilder(
                context,
                list: cubit.search,
                isSearch: true,
                isLoading: state is NewsGetSearchLoadingState,
                error: cubit.errors['search'],
                onRetry: () => cubit.getSearch(searchController.text),
              ),
            ),
          ],
        );

        if (!widget.showAppBar) {
          return body;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'بحث',
              style: PressTextStyles.headline(color: palette.ink),
            ),
          ),
          body: body,
        );
      },
    );
  }
}
