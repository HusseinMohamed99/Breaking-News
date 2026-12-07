import 'package:breaking_news/main.dart';
import 'package:breaking_news/modules/gates/force_update_screen.dart';
import 'package:breaking_news/modules/gates/maintenance_screen.dart';
import 'package:breaking_news/modules/onboarding/onboarding_screen.dart';
import 'package:breaking_news/shared/services/remote_config_service.dart';
import 'package:breaking_news/shared/styles/dlwaqti_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('compareSemanticVersions', () {
    test('compares versions numerically segment by segment', () {
      expect(compareSemanticVersions('2.0.0', '2.0.0'), 0);
      expect(compareSemanticVersions('2.0', '2.0.0'), 0);
      expect(compareSemanticVersions('2.0.0+2', '2.0.0'), 0);
      expect(compareSemanticVersions('2.0.0-beta.1', '2.0.0'), 0);

      expect(compareSemanticVersions('2.10.0', '2.2.0'), 1);
      expect(compareSemanticVersions('2.2.0', '2.10.0'), -1);
      expect(compareSemanticVersions('10.0.0', '2.9.9'), 1);

      expect(compareSemanticVersions('1.9.9', '2.0.0'), -1);
      expect(compareSemanticVersions('2.0.1', '2.0.0'), 1);
      expect(compareSemanticVersions('2.0.0', '2.0.1'), -1);
    });
  });

  group('evaluateAppGate and Sentry guard', () {
    test('returns ready when maintenance is false and version >= minimum', () {
      final result = evaluateAppGate(
        currentVersion: '2.0.0',
        minSupportedVersion: '2.0.0',
        maintenanceMode: false,
        debugForceMaintenance: false,
        debugForceUpdate: false,
      );

      expect(result.decision, AppGateDecision.ready);
      expect(result.maintenanceMode, isFalse);
      expect(result.minSupportedVersion, '2.0.0');
    });

    test('returns forceUpdate when current version is older than minimum', () {
      final result = evaluateAppGate(
        currentVersion: '2.0.0',
        minSupportedVersion: '2.10.0',
        maintenanceMode: false,
        debugForceMaintenance: false,
        debugForceUpdate: false,
      );

      expect(result.decision, AppGateDecision.forceUpdate);
    });

    test('returns maintenance and gives maintenance priority over forceUpdate',
        () {
      final result = evaluateAppGate(
        currentVersion: '1.0.0',
        minSupportedVersion: '2.5.0',
        maintenanceMode: true,
        debugForceMaintenance: false,
        debugForceUpdate: false,
      );

      expect(result.decision, AppGateDecision.maintenance);
      expect(result.maintenanceMode, isTrue);
    });

    test('supports debug overrides in debug/test mode', () {
      final forcedMaint = evaluateAppGate(
        currentVersion: '2.0.0',
        minSupportedVersion: '2.0.0',
        maintenanceMode: false,
        debugForceMaintenance: true,
        debugForceUpdate: false,
      );
      expect(forcedMaint.decision, AppGateDecision.maintenance);

      final forcedUpdate = evaluateAppGate(
        currentVersion: '2.0.0',
        minSupportedVersion: '2.0.0',
        maintenanceMode: false,
        debugForceMaintenance: false,
        debugForceUpdate: true,
      );
      expect(forcedUpdate.decision, AppGateDecision.forceUpdate);
    });

    test('AppGateService.evaluate handles fetcher failures gracefully',
        () async {
      final result = await AppGateService.evaluate(
        fetcher: () async => throw Exception('offline'),
        debugForceMaintenance: false,
        debugForceUpdate: false,
      );

      expect(result.decision, AppGateDecision.ready);
      expect(result.minSupportedVersion, defaultMinSupportedVersion);
    });

    test('AppGateService.evaluate reads fake Remote Config values cleanly',
        () async {
      final updateResult = await AppGateService.evaluate(
        currentVersion: '2.0.0',
        fetcher: () async => const RemoteConfigValues(
          minSupportedVersion: '2.1.0',
          maintenanceMode: false,
        ),
        debugForceMaintenance: false,
        debugForceUpdate: false,
      );
      expect(updateResult.decision, AppGateDecision.forceUpdate);

      final maintResult = await AppGateService.evaluate(
        currentVersion: '2.0.0',
        fetcher: () async => const RemoteConfigValues(
          minSupportedVersion: '2.0.0',
          maintenanceMode: true,
        ),
        debugForceMaintenance: false,
        debugForceUpdate: false,
      );
      expect(maintResult.decision, AppGateDecision.maintenance);
    });

    test('initializeFirebaseSafely returns false instead of throwing on error',
        () async {
      final ok = await AppGateService.initializeFirebaseSafely(
        initializer: () async => throw StateError('No Firebase config'),
      );
      expect(ok, isFalse);
    });

    test('shouldEnableSentry is false when DSN is empty or whitespace', () {
      expect(shouldEnableSentry(''), isFalse);
      expect(shouldEnableSentry('   '), isFalse);
      expect(
        shouldEnableSentry('https://public@example.invalid/1'),
        isTrue,
      );
    });
  });

  group('Gate screens UI', () {
    Widget wrapGate(Widget child) {
      return MaterialApp(
        locale: const Locale('ar'),
        theme: DlwaqtiTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: child,
        ),
      );
    }

    testWidgets('MaintenanceScreen renders Arabic copy and invokes onRetry',
        (tester) async {
      var retried = false;
      await tester.pumpWidget(
        wrapGate(
          MaintenanceScreen(
            onRetry: () async {
              retried = true;
            },
          ),
        ),
      );

      expect(find.text('صيانة مجدولة'), findsOneWidget);
      expect(find.text('التطبيق قيد الصيانة حالياً'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('ForceUpdateScreen renders version copy and invokes onRecheck',
        (tester) async {
      var rechecked = false;
      await tester.pumpWidget(
        wrapGate(
          ForceUpdateScreen(
            currentVersion: '2.0.0',
            minSupportedVersion: '2.2.0',
            onRecheck: () async {
              rechecked = true;
            },
          ),
        ),
      );

      expect(find.text('تحديث مطلوب'), findsOneWidget);
      expect(find.text('يتوفر إصدار جديد من التطبيق'), findsOneWidget);
      expect(
        find.text('الإصدار الحالي: 2.0.0  •  الحد الأدنى المطلوب: 2.2.0'),
        findsOneWidget,
      );
      expect(find.text('إعادة التحقق'), findsOneWidget);

      await tester.tap(find.text('إعادة التحقق'));
      await tester.pump();
      expect(rechecked, isTrue);
    });

    testWidgets('MyApp blocks on MaintenanceScreen until retry returns ready',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await tester.pumpWidget(
        MyApp(
          isDark: false,
          showOnboarding: true,
          initialGateResult: const AppGateResult(
            decision: AppGateDecision.maintenance,
            currentVersion: '2.0.0',
            minSupportedVersion: '2.0.0',
            maintenanceMode: true,
          ),
          recheckGate: () async => const AppGateResult(
            decision: AppGateDecision.ready,
            currentVersion: '2.0.0',
            minSupportedVersion: '2.0.0',
            maintenanceMode: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MaintenanceScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.byType(MaintenanceScreen), findsNothing);
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });
  });
}
