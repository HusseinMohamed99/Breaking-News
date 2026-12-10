import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Current semantic app version matching pubspec.yaml (`2.3.0+5`).
const String currentAppVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '2.3.0',
);

/// Default minimum supported version when Remote Config is unavailable.
const String defaultMinSupportedVersion = '2.0.0';

/// Remote Config key for the minimum supported semantic version.
const String minSupportedVersionKey = 'min_supported_version';

/// Remote Config key toggling the maintenance notice screen.
const String maintenanceModeKey = 'maintenance_mode';

/// Sentry DSN provided at compile time via `--dart-define=SENTRY_DSN=...`.
const String sentryDsnFromEnv = String.fromEnvironment('SENTRY_DSN');

/// Sentry environment name provided via `--dart-define=APP_ENV=...`.
const String appEnvFromEnv = String.fromEnvironment(
  'APP_ENV',
  defaultValue: 'development',
);

const bool _debugForceMaintenanceEnv =
    bool.fromEnvironment('FORCE_MAINTENANCE');
const bool _debugForceUpdateEnv = bool.fromEnvironment('FORCE_UPDATE');

/// Startup gate outcome evaluated before mounting the main news experience.
enum AppGateDecision {
  ready,
  maintenance,
  forceUpdate,
}

/// Snapshot of Remote Config values read at startup or on user retry.
class RemoteConfigValues {
  const RemoteConfigValues({
    required this.minSupportedVersion,
    required this.maintenanceMode,
  });

  final String minSupportedVersion;
  final bool maintenanceMode;
}

/// Result of evaluating maintenance and version constraints against app state.
class AppGateResult {
  const AppGateResult({
    required this.decision,
    required this.currentVersion,
    required this.minSupportedVersion,
    required this.maintenanceMode,
  });

  final AppGateDecision decision;
  final String currentVersion;
  final String minSupportedVersion;
  final bool maintenanceMode;
}

/// Function returning Remote Config values (overridable in unit tests).
typedef RemoteConfigFetcher = Future<RemoteConfigValues> Function();

/// Returns `true` only when a non-empty Sentry DSN is configured.
bool shouldEnableSentry(String dsn) => dsn.trim().isNotEmpty;

/// Compares two semantic version strings segment-by-segment numerically.
///
/// Strips optional `-prerelease` and `+build` metadata before comparing integer
/// segments, padding shorter versions with zeros (e.g. `2.0` == `2.0.0`,
/// `2.10.0` > `2.2.0`). Returns `-1`, `0`, or `1`.
int compareSemanticVersions(String versionA, String versionB) {
  final partsA = _parseVersionSegments(versionA);
  final partsB = _parseVersionSegments(versionB);
  final maxLength =
      partsA.length > partsB.length ? partsA.length : partsB.length;

  for (var i = 0; i < maxLength; i++) {
    final segA = i < partsA.length ? partsA[i] : 0;
    final segB = i < partsB.length ? partsB[i] : 0;
    if (segA < segB) return -1;
    if (segA > segB) return 1;
  }
  return 0;
}

List<int> _parseVersionSegments(String raw) {
  final normalized = raw.trim().split('+').first.split('-').first.trim();
  if (normalized.isEmpty) return const [0];
  return normalized
      .split('.')
      .map((segment) => int.tryParse(segment.trim()) ?? 0)
      .toList(growable: false);
}

/// Evaluates startup gates cleanly from Remote Config values and debug overrides.
///
/// Debug overrides via `--dart-define=FORCE_MAINTENANCE=true` or
/// `--dart-define=FORCE_UPDATE=true` are strictly guarded by [kDebugMode].
AppGateResult evaluateAppGate({
  required String currentVersion,
  required String minSupportedVersion,
  required bool maintenanceMode,
  bool? debugForceMaintenance,
  bool? debugForceUpdate,
}) {
  final forceMaintenance =
      kDebugMode && (debugForceMaintenance ?? _debugForceMaintenanceEnv);
  final forceUpdate = kDebugMode && (debugForceUpdate ?? _debugForceUpdateEnv);

  final effectiveMaintenance = forceMaintenance || maintenanceMode;
  final effectiveMinVersion = minSupportedVersion.trim().isEmpty
      ? defaultMinSupportedVersion
      : minSupportedVersion.trim();

  final AppGateDecision decision;
  if (effectiveMaintenance) {
    decision = AppGateDecision.maintenance;
  } else if (forceUpdate ||
      compareSemanticVersions(currentVersion, effectiveMinVersion) < 0) {
    decision = AppGateDecision.forceUpdate;
  } else {
    decision = AppGateDecision.ready;
  }

  return AppGateResult(
    decision: decision,
    currentVersion: currentVersion,
    minSupportedVersion: effectiveMinVersion,
    maintenanceMode: effectiveMaintenance,
  );
}

/// Coordinates safe Firebase initialization and Remote Config gate checks.
class AppGateService {
  const AppGateService._();

  /// Initializes Firebase safely without throwing if config or platform fails.
  static Future<bool> initializeFirebaseSafely({
    Future<FirebaseApp> Function()? initializer,
  }) async {
    try {
      if (Firebase.apps.isNotEmpty) return true;
      await (initializer ?? () => Firebase.initializeApp())();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetches Remote Config (or [fetcher] in tests) and computes the gate state.
  static Future<AppGateResult> evaluate({
    RemoteConfigFetcher? fetcher,
    String currentVersion = currentAppVersion,
    bool? debugForceMaintenance,
    bool? debugForceUpdate,
  }) async {
    var values = const RemoteConfigValues(
      minSupportedVersion: defaultMinSupportedVersion,
      maintenanceMode: false,
    );

    try {
      values = await (fetcher ?? _fetchFromFirebase)();
    } catch (_) {
      // Keep safe defaults if Remote Config fetch fails or is unavailable.
    }

    return evaluateAppGate(
      currentVersion: currentVersion,
      minSupportedVersion: values.minSupportedVersion,
      maintenanceMode: values.maintenanceMode,
      debugForceMaintenance: debugForceMaintenance,
      debugForceUpdate: debugForceUpdate,
    );
  }

  static Future<RemoteConfigValues> _fetchFromFirebase() async {
    final initialized = await initializeFirebaseSafely();
    if (!initialized) {
      return const RemoteConfigValues(
        minSupportedVersion: defaultMinSupportedVersion,
        maintenanceMode: false,
      );
    }

    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 4),
        minimumFetchInterval:
            kDebugMode ? Duration.zero : const Duration(minutes: 5),
      ),
    );
    await remoteConfig.setDefaults(const {
      minSupportedVersionKey: defaultMinSupportedVersion,
      maintenanceModeKey: false,
    });

    try {
      await remoteConfig.fetchAndActivate();
    } catch (_) {
      // Fall back to activated cached values or defaults when offline.
    }

    final minVersion = remoteConfig.getString(minSupportedVersionKey).trim();
    return RemoteConfigValues(
      minSupportedVersion:
          minVersion.isEmpty ? defaultMinSupportedVersion : minVersion,
      maintenanceMode: remoteConfig.getBool(maintenanceModeKey),
    );
  }
}
