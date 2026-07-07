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

  // Flavor helper
  static Flavor get flavor {
    const name = String.fromEnvironment('FLAVOR');
    return Flavor.values.firstWhere(
      (e) => e.name == name,
      orElse: () => Flavor.development,
    );
  }
}

class _StorageConfig {
  const _StorageConfig();
  String get localBox => const String.fromEnvironment('LOCAL_STORAGE');
}

class _ApiConfig {
  const _ApiConfig();
  static const _base = String.fromEnvironment('BASE_URL');

  String baseUrl({String? version}) {
    if (version == null || version.isEmpty) {
      return _base.endsWith('/') ? _base : '$_base/';
    }
    return "$_base/$version/";
  }

  /// The endpoint used to silently refresh an expired access token.
  /// Override per flavor with `--dart-define=REFRESH_TOKEN_ENDPOINT=...`
  String get refreshTokenEndpoint => const String.fromEnvironment(
        'REFRESH_TOKEN_ENDPOINT',
        defaultValue: 'user/api/v1/refresh-token',
      );
}

class _FeatureConfig {
  const _FeatureConfig();

  // Flag for bypassing login/UI during prototype
  bool get isDemoMode => const bool.fromEnvironment('DEMO_MODE');

  // Flag for toggling Firebase initialization
  bool get isFirebaseEnabled => const bool.fromEnvironment('FIREBASE_ENABLED');

  // Flag for toggling Crashlytics
  bool get isCrashlyticsEnabled => const bool.fromEnvironment('CRASHLYTICS_ENABLED');

  // Can add more feature flags here (e.g., enableAnalytics, useMockService)
}
