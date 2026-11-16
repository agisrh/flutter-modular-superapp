import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';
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

  // Secure writes run one after another, so the refresh token never lands before the access token
  // it belongs to, and a logout cannot be undone by a write that was still in flight.
  Future<void> _secureWrites = Future<void>.value();

  AppStorageImpl(this._hive, @Named('secure') this._secure);

  @override
  Future<void> init() async {
    // Initialize both storage providers in parallel.
    await Future.wait([_hive.init(), _secure.init()]);

    // Pre-load secure tokens into memory cache for synchronous access. An unreadable keystore must
    // not stop the app from starting: the user signs in again.
    try {
      final tokens = await Future.wait<dynamic>([
        _secure.get('accessToken') as Future<dynamic>,
        _secure.get('refreshToken') as Future<dynamic>,
      ]);
      _accessTokenCache = tokens[0] as String?;
      _refreshTokenCache = tokens[1] as String?;
    } catch (error, stackTrace) {
      dev.log(
        'Could not read the stored session; starting signed out',
        name: 'AppStorage',
        error: error,
        stackTrace: stackTrace,
      );
      _accessTokenCache = null;
      _refreshTokenCache = null;
      _enqueueSecure(() async {
        await _secure.delete('accessToken');
        await _secure.delete('refreshToken');
      }).ignore();
    }
  }

  /// Completes when every secure write requested so far has finished (failed writes are logged).
  @visibleForTesting
  Future<void> get pendingSecureWrites => _secureWrites;

  /// Runs [write] after the writes already queued. The returned future carries [write]'s own
  /// outcome; the queue itself never fails, so one bad write cannot block the next.
  Future<void> _enqueueSecure(Future<void> Function() write) {
    final result = _secureWrites.then((_) => write());
    _secureWrites = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        dev.log(
          'Secure storage write failed',
          name: 'AppStorage',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
    return result;
  }

  @override
  Future<void> logout() async {
    // Clear in-memory cache
    _accessTokenCache = null;
    _refreshTokenCache = null;

    // Clear persistent secure storage, after any write that is still in flight.
    await _enqueueSecure(() async {
      await _secure.delete('accessToken');
      await _secure.delete('refreshToken');
    });
  }

  @override
  String get accessToken => _accessTokenCache ?? '';
  @override
  set accessToken(String value) {
    _accessTokenCache = value;
    _enqueueSecure(() => _secure.put('accessToken', value)).ignore();
  }

  @override
  String get refreshToken => _refreshTokenCache ?? '';
  @override
  set refreshToken(String value) {
    _refreshTokenCache = value;
    _enqueueSecure(() => _secure.put('refreshToken', value)).ignore();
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
