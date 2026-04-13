import 'package:injectable/injectable.dart';
import 'local_storage_provider.dart';

/// High-level interface for application-specific local storage.
/// 
/// This service provides type-safe access to common application data 
/// such as tokens, settings, and flags.
abstract class AppStorage {
  /// Initializes the underlying storage provider.
  Future<void> init();

  /// Clears authentication data and session-related information.
  void logout();

  /// The authentication token used for API requests.
  String get authToken;
  set authToken(String value);

  /// Firebase Cloud Messaging token for push notifications.
  String get fcmToken;
  set fcmToken(String value);

  /// Current application language (e.g., 'id', 'en').
  String get language;
  set language(String value);

  /// Theme mode: 'light', 'dark', or 'system'.
  String get themeMode;
  set themeMode(String value);
}

/// Hive-based implementation of [AppStorage].
@LazySingleton(as: AppStorage)
class AppStorageImpl implements AppStorage {
  final LocalStorageProvider _storage;

  AppStorageImpl(this._storage);

  @override
  Future<void> init() => _storage.init();

  @override
  void logout() {
    authToken = '';
  }

  @override
  String get authToken => _storage.get('authToken') ?? '';
  @override
  set authToken(String value) => _storage.put('authToken', value);

  @override
  String get fcmToken => _storage.get('fcmToken') ?? '';
  @override
  set fcmToken(String value) => _storage.put('fcmToken', value);

  @override
  String get language => _storage.get('language') ?? 'id';
  @override
  set language(String value) => _storage.put('language', value);

  @override
  String get themeMode => _storage.get('themeMode') ?? 'system';
  @override
  set themeMode(String value) => _storage.put('themeMode', value);
}
