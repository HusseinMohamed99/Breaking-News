import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GeneralScreen extends StatelessWidget {
  const GeneralScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = NewsCubit.get(context);

        return articleBuilder(
          context,
          list: cubit.general,
          isLoading: state is NewsGetGeneralLoadingState,
          error: cubit.errors['general'],
          onRetry: () => cubit.getGeneral(forceRefresh: true),
        );
      },
    );
  }
}
