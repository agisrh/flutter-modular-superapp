import 'local_storage_provider.dart';
import 'package:injectable/injectable.dart';

/// High-level interface for application-specific local storage.
///
/// This service provides type-safe access to common application data
/// such as tokens, settings, and flags.
abstract class AppStorage {
  /// Initializes the underlying storage provider.
  Future<void> init();

  /// Clears authentication data and session-related information.
  Future<void> logout();

  /// The primary authentication token used for API requests.
  String get accessToken;
  set accessToken(String value);

  /// The token used to refresh the session.
  String get refreshToken;
  set refreshToken(String value);

  /// Firebase Cloud Messaging token for push notifications.
  String get fcmToken;
  set fcmToken(String value);

  /// Current application language (e.g., 'id', 'en').
  String get language;
  set language(String value);

  /// Theme mode: 'light', 'dark', or 'system'.
  String get themeMode;
  set themeMode(String value);

  /// Flag indicating if the user has completed onboarding.
  bool get hasSeenOnboarding;
  set hasSeenOnboarding(bool value);
}

/// Hybrid implementation of [AppStorage] using Hive and Secure Storage.
@LazySingleton(as: AppStorage)
class AppStorageImpl implements AppStorage {
  final LocalStorageProvider _hive;
  final LocalStorageProvider _secure;

  // In-memory cache for asynchronous secure storage values.
  String? _accessTokenCache;
  String? _refreshTokenCache;

  AppStorageImpl(
    this._hive,
    @Named('secure') this._secure,
  );

  @override
  Future<void> init() async {
    // Initialize both storage providers in parallel.
    await Future.wait([
      _hive.init(),
      _secure.init(),
    ]);

    // Pre-load secure tokens into memory cache for synchronous access.
    final tokens = await Future.wait<dynamic>([
      _secure.get('accessToken') as Future<dynamic>,
      _secure.get('refreshToken') as Future<dynamic>,
    ]);
    _accessTokenCache = tokens[0] as String?;
    _refreshTokenCache = tokens[1] as String?;
  }

  @override
  Future<void> logout() async {
    // Clear in-memory cache
    _accessTokenCache = null;
    _refreshTokenCache = null;

    // Clear persistent secure storage
    await Future.wait<dynamic>([
      _secure.delete('accessToken') as Future<dynamic>,
      _secure.delete('refreshToken') as Future<dynamic>,
    ]);
  }

  @override
  String get accessToken => _accessTokenCache ?? '';
  @override
  set accessToken(String value) {
    _accessTokenCache = value;
    _secure.put('accessToken', value);
  }

  @override
  String get refreshToken => _refreshTokenCache ?? '';
  @override
  set refreshToken(String value) {
    _refreshTokenCache = value;
    _secure.put('refreshToken', value);
  }

  @override
  String get fcmToken => _hive.get('fcmToken') ?? '';
  @override
  set fcmToken(String value) => _hive.put('fcmToken', value);

  @override
  String get language => _hive.get('language') ?? 'id';
  @override
  set language(String value) => _hive.put('language', value);

  @override
  String get themeMode => _hive.get('themeMode') ?? 'system';
  @override
  set themeMode(String value) => _hive.put('themeMode', value);

  @override
  bool get hasSeenOnboarding => _hive.get('hasSeenOnboarding') ?? false;
  @override
  set hasSeenOnboarding(bool value) => _hive.put('hasSeenOnboarding', value);
}
