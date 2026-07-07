import 'dart:async';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio_api_services/dio_api_services.dart';
import '../session/session_event_bus.dart';

/// Endpoints that are excluded from the refresh-token / session-expired flow.
/// A 401 on these paths means wrong credentials — let the Bloc handle it.
const _authEndpoints = [
  'authenticate',
  'login',
  'refresh-token',
];

@lazySingleton
class CoreAuthInterceptor extends Interceptor {
  final AppStorage _storage;

  /// A dedicated Dio instance used **only** for the refresh-token call.
  /// It intentionally has NO interceptors to avoid an infinite 401 loop.
  late final Dio _refreshDio;

  /// Guards against multiple simultaneous refresh attempts.
  bool _isRefreshing = false;
  final _refreshCompleter = Completer<bool>();

  CoreAuthInterceptor(this._storage) {
    _refreshDio = Dio(
      BaseOptions(
        baseUrl: AppEnv.api.baseUrl(),
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        receiveDataWhenStatusError: true,
      ),
    );
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.accessToken;
    final language = _storage.language;

    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    options.headers['Accept-Language'] = language;

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return super.onError(err, handler);
    }

    final path = err.requestOptions.path;
    final isAuthEndpoint = _authEndpoints.any((e) => path.contains(e));

    if (isAuthEndpoint) {
      // Wrong credentials on login — let the Bloc handle the error normally.
      return super.onError(err, handler);
    }

    // Protected endpoint got 401 — attempt to refresh the token.
    final refreshToken = _storage.refreshToken;

    if (refreshToken.isEmpty) {
      // No refresh token available → logout immediately.
      _handleSessionExpired();
      return super.onError(err, handler);
    }

    final refreshed = await _refreshAccessToken(refreshToken);

    if (refreshed) {
      // Retry the original request with the new access token.
      try {
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer ${_storage.accessToken}';
        final retryResponse = await _refreshDio.fetch(retryOptions);
        return handler.resolve(retryResponse);
      } catch (e) {
        _handleSessionExpired();
        return super.onError(err, handler);
      }
    } else {
      // Refresh failed → logout and redirect to login.
      _handleSessionExpired();
      return super.onError(err, handler);
    }
  }

  /// Calls the refresh-token endpoint and saves new tokens to storage.
  ///
  /// Returns `true` if successful, `false` otherwise.
  Future<bool> _refreshAccessToken(String refreshToken) async {
    if (_isRefreshing) {
      // If another request is already refreshing, wait for it.
      return _refreshCompleter.future;
    }

    _isRefreshing = true;

    try {
      final response = await _refreshDio.post(
        AppEnv.api.refreshTokenEndpoint,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data as Map<String, dynamic>;
      final newAccessToken = data['token'] as String?;
      final newRefreshToken = data['refreshToken'] as String?;

      if (newAccessToken == null || newAccessToken.isEmpty) {
        _refreshCompleter.complete(false);
        return false;
      }

      // Persist the new tokens.
      _storage.accessToken = newAccessToken;
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        _storage.refreshToken = newRefreshToken;
      }

      _refreshCompleter.complete(true);
      return true;
    } catch (_) {
      _refreshCompleter.complete(false);
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  void _handleSessionExpired() {
    _storage.logout();
    SessionEventBus.instance.emit(SessionExpired());
  }
}
