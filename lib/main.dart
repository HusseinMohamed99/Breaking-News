import 'package:breaking_news/bloc_observer.dart';
import 'package:breaking_news/core/services/notifications/notification_service.dart';
import 'package:breaking_news/layout/news_app/news_layout.dart';
import 'package:breaking_news/modules/article/article_detail_screen.dart';
import 'package:breaking_news/modules/gates/force_update_screen.dart';
import 'package:breaking_news/modules/gates/maintenance_screen.dart';
import 'package:breaking_news/modules/onboarding/onboarding_screen.dart';
import 'package:breaking_news/shared/cubit/cubit.dart';
import 'package:breaking_news/shared/cubit/states.dart';
import 'package:breaking_news/shared/enum/enum.dart';
import 'package:breaking_news/shared/l10n/arabic_localizations.dart';
import 'package:breaking_news/shared/network/local/cache_helper.dart';
import 'package:breaking_news/shared/services/remote_config_service.dart';
import 'package:breaking_news/shared/styles/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  Bloc.observer = MyBlocObserver();
  await CacheHelper.init();
  await AppGateService.initializeFirebaseSafely();

  final AppGateResult gateResult = await AppGateService.evaluate();
  final bool? isDark = CacheHelper.getBoolean(key: 'isDark');
  final bool onboardingDone =
      CacheHelper.getBoolean(key: onboardingDoneKey) ?? false;

  Widget buildApp() => MyApp(
        isDark: isDark,
        showOnboarding: !onboardingDone,
        initialGateResult: gateResult,
      );

  if (shouldEnableSentry(sentryDsnFromEnv)) {
    await SentryFlutter.init(
      (options) {
        options.dsn = sentryDsnFromEnv.trim();
        options.environment = appEnvFromEnv;
      },
      appRunner: () => runApp(buildApp()),
    );
  } else {
    runApp(buildApp());
  }
}

class MyApp extends StatefulWidget {
  final bool? isDark;
  final bool showOnboarding;
  final AppGateResult? initialGateResult;
  final Future<AppGateResult> Function()? recheckGate;

  const MyApp({
    super.key,
    this.isDark,
    this.showOnboarding = false,
    this.initialGateResult,
    this.recheckGate,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late AppGateResult _gateResult;
  late final NewsCubit _newsCubit;
  bool _isCheckingGate = false;

  @override
  void initState() {
    super.initState();
    _gateResult = widget.initialGateResult ??
        const AppGateResult(
          decision: AppGateDecision.ready,
          currentVersion: currentAppVersion,
          minSupportedVersion: defaultMinSupportedVersion,
          maintenanceMode: false,
        );
    _newsCubit = NewsCubit(
      notificationService: LocalNotificationService(),
    )..changeAppMode(fromShared: widget.isDark);
    _newsCubit.initializeNotifications(
      onNotificationTap: (article) {
        _navigatorKey.currentState?.push(
          MaterialPageRoute<void>(
            builder: (_) => ArticleDetailScreen(article: article),
          ),
        );
      },
    );
    if (_gateResult.decision == AppGateDecision.ready) {
      _newsCubit.getGeneral();
    }
  }

  @override
  void dispose() {
    _newsCubit.close();
    super.dispose();
  }

  Future<void> _handleRecheckGate() async {
    if (_isCheckingGate) return;
    setState(() {
      _isCheckingGate = true;
    });
    final nextResult = await (widget.recheckGate ?? AppGateService.evaluate)();
    if (!mounted) return;
    final becameReady = _gateResult.decision != AppGateDecision.ready &&
        nextResult.decision == AppGateDecision.ready;
    setState(() {
      _gateResult = nextResult;
      _isCheckingGate = false;
    });
    if (becameReady) {
      _newsCubit.getGeneral();
    }
  }

  Widget _buildHome() {
    switch (_gateResult.decision) {
      case AppGateDecision.maintenance:
        return MaintenanceScreen(
          isChecking: _isCheckingGate,
          onRetry: _handleRecheckGate,
        );
      case AppGateDecision.forceUpdate:
        return ForceUpdateScreen(
          currentVersion: _gateResult.currentVersion,
          minSupportedVersion: _gateResult.minSupportedVersion,
          isChecking: _isCheckingGate,
          onRecheck: _handleRecheckGate,
        );
      case AppGateDecision.ready:
        return widget.showOnboarding
            ? const OnboardingScreen()
            : const NewsScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NewsCubit>.value(
          value: _newsCubit,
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
                navigatorKey: _navigatorKey,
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
                home: _buildHome(),
              );
            },
          );
        },
      ),
    );
  }
}
