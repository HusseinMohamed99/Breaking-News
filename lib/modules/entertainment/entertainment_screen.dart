import 'package:breaking_news/shared/components/widgets.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EntertainmentScreen extends StatelessWidget {
  const EntertainmentScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NewsCubit, NewsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = NewsCubit.get(context);

        return articleBuilder(
          context,
          list: cubit.entertainment,
          isLoading: state is NewsGetEntertainmentLoadingState,
          error: cubit.errors['entertainment'],
          onRetry: () => cubit.getEntertainment(forceRefresh: true),
        );
      },
    );
  }
}
