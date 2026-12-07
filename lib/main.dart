import 'package:breaking_news/bloc_observer.dart';
import 'package:breaking_news/layout/news_app/news_layout.dart';
import 'package:breaking_news/modules/onboarding/onboarding_screen.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/enum/enum.dart';
import 'package:breaking_news/shared/l10n/arabic_localizations.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/styles/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  Bloc.observer = MyBlocObserver();
  await CacheHelper.init();

  bool? isDark = CacheHelper.getBoolean(key: 'isDark');
  final bool onboardingDone =
      CacheHelper.getBoolean(key: onboardingDoneKey) ?? false;

  runApp(MyApp(isDark: isDark, showOnboarding: !onboardingDone));
}

class MyApp extends StatelessWidget {
  final bool? isDark;
  final bool showOnboarding;

  const MyApp({
    super.key,
    this.isDark,
    this.showOnboarding = false,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // Only the General feed is fetched at startup. The other six
          // categories load lazily when their tab is tapped.
          create: (context) => NewsCubit()
            ..getGeneral()
            ..changeAppMode(
              fromShared: isDark,
            ),
        ),
      ],
      child: BlocConsumer<NewsCubit, NewsStates>(
        listener: (context, state) {},
        builder: (context, state) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
          ]);
          return ScreenUtilInit(
            designSize: const Size(360, 690),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return MaterialApp(
                title: 'أخبار دلوقتي',
                debugShowCheckedModeBanner: false,
                locale: const Locale('ar'),
                supportedLocales: const [Locale('ar')],
                localizationsDelegates: ArabicLocalizations.delegates,
                theme: getThemeData[AppTheme.lightTheme],
                darkTheme: getThemeData[AppTheme.darkTheme],
                themeMode: NewsCubit.get(context).isDark
                    ? ThemeMode.dark
                    : ThemeMode.light,
                home: showOnboarding
                    ? const OnboardingScreen()
                    : const NewsScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
