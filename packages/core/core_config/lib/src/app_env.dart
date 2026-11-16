import 'package:core_config/src/api_service_registry.dart';
import 'package:core_config/src/env_rules.dart';

enum Flavor {
  development,
  staging,
  production,
}

class AppEnv {
  // Namespaced Configs
  static const storage = _StorageConfig();
  static const api = _ApiConfig();
  static const features = _FeatureConfig();

  /// True in release builds, where missing configuration must fail loudly.
  static const bool isStrict = bool.fromEnvironment('dart.vm.product');

  /// Whether `BASE_URL` must be a real https URL. Demo builds answer every
  /// call from in-app fixtures, so they do not need a backend.
  static const bool requiresBackend =
      isStrict && !bool.fromEnvironment('DEMO_MODE');

  // Flavor helper
  static Flavor get flavor => EnvRules.resolveFlavor(
        const String.fromEnvironment('FLAVOR'),
        strict: isStrict,
      );

  /// Validates the build configuration once at startup and reports every
  /// problem together. Throws [EnvConfigException] when something is wrong.
  static void validate([ApiServiceRegistry? services]) {
    final problems = EnvRules.validate(
      baseUrl: const String.fromEnvironment('BASE_URL'),
      flavor: const String.fromEnvironment('FLAVOR'),
      localBox: const String.fromEnvironment('LOCAL_STORAGE'),
      strict: isStrict,
      baseUrlStrict: requiresBackend,
      serviceRegistry: services,
    );
    if (problems.isNotEmpty) throw EnvConfigException(problems);
  }
}

class _StorageConfig {
  const _StorageConfig();
  String get localBox => EnvRules.resolveLocalBox(
        const String.fromEnvironment('LOCAL_STORAGE'),
        strict: AppEnv.isStrict,
      );
}

class _ApiConfig {
  const _ApiConfig();
  static const _defaultBaseUrl = 'https://api.example.test';
  static const _defaultRefreshTokenEndpoint = 'api/v1/auth/refresh';
  static const _base = String.fromEnvironment('BASE_URL');
  static const _refreshEndpoint = String.fromEnvironment(
    'REFRESH_TOKEN_ENDPOINT',
    defaultValue: _defaultRefreshTokenEndpoint,
  );

  /// Base URL from `BASE_URL`. Release builds fail when it is missing or not
  /// https; debug builds fall back to the development host.
  String baseUrl({String? version}) {
    final base = EnvRules.resolveBaseUrl(
      _base,
      fallback: _defaultBaseUrl,
      strict: AppEnv.requiresBackend,
    );
    if (version == null || version.isEmpty) return base;
    return '$base$version/';
  }

  /// The endpoint used to silently refresh an expired access token.
  /// Override per flavor with `--dart-define=REFRESH_TOKEN_ENDPOINT=...`
  String get refreshTokenEndpoint {
    final trimmed = _refreshEndpoint.trim();
    return trimmed.isEmpty ? _defaultRefreshTokenEndpoint : trimmed;
  }
}

class _FeatureConfig {
  const _FeatureConfig();

  // Flag for bypassing login/UI during prototype
  bool get isDemoMode => const bool.fromEnvironment('DEMO_MODE');

  // Flag for toggling Firebase initialization
  bool get isFirebaseEnabled => const bool.fromEnvironment('FIREBASE_ENABLED');

  // Flag for toggling Crashlytics
  bool get isCrashlyticsEnabled =>
      const bool.fromEnvironment('CRASHLYTICS_ENABLED');

  // Can add more feature flags here (e.g., enableAnalytics, useMockService)
}
