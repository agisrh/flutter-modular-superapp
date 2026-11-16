import 'dart:async';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import '../auth/api_auth.dart';
import '../auth/auth_scheme.dart';
import '../auth/token_refresh_config.dart';
import '../auth/token_source.dart';
import '../session/session_event_bus.dart';

/// Endpoints that are excluded from the refresh-token / session-expired flow.
/// A 401 on these paths means wrong credentials — let the Bloc handle it.
const _authEndpoints = [
  'authenticate',
  'login',
  'refresh-token',
];

/// Whether [path] targets an authentication endpoint.
///
/// For standard auth endpoints (`authenticate`, `login`, `refresh-token`),
/// matches the last path segment.
/// For the configured [refreshEndpoint], [path] must match the full path
/// or end with `/<refreshEndpoint>`.
bool isAuthEndpointPath(String path, {String? refreshEndpoint}) {
  final uri = Uri.tryParse(path);
  final segments = (uri?.pathSegments ?? path.split('/'))
      .where((segment) => segment.isNotEmpty)
      .toList();
  if (segments.isEmpty) return false;

  final last = segments.last.toLowerCase();
  if (_authEndpoints.contains(last)) {
    return true;
  }

  if (refreshEndpoint != null && refreshEndpoint.isNotEmpty) {
    final rawPath = uri != null && uri.path.isNotEmpty ? uri.path : path;
    final cleanPath = rawPath
        .replaceAll(RegExp(r'^/+'), '')
        .replaceAll(RegExp(r'/+$'), '')
        .toLowerCase();

    final cleanRefresh =
        (Uri.tryParse(refreshEndpoint)?.path ?? refreshEndpoint)
            .replaceAll(RegExp(r'^/+'), '')
            .replaceAll(RegExp(r'/+$'), '')
            .toLowerCase();

    if (cleanRefresh.isNotEmpty &&
        (cleanPath == cleanRefresh || cleanPath.endsWith('/$cleanRefresh'))) {
      return true;
    }
  }

  return false;
}

/// The result classification of a token refresh attempt.
enum RefreshResult {
  success,
  invalidToken,
  transientFailure,
}

@lazySingleton
class CoreAuthInterceptor extends Interceptor {
  final AppStorage _storage;
  final ApiAuth? auth;

  /// A dedicated Dio instance used **only** for the refresh-token call.
  /// It intentionally has NO interceptors to avoid an infinite 401 loop.
  late final Dio _refreshDio;

  /// Guards against multiple simultaneous refresh attempts.
  Completer<RefreshResult>? _refreshCompleter;

  // The optional parameters are for code that builds an interceptor by hand (per-service clients,
  // tests). @ignoreParam keeps injectable from asking GetIt for them: none of them is registered.
  CoreAuthInterceptor(
    this._storage, {
    @ignoreParam ApiAuth? auth,
    @ignoreParam String? refreshBaseUrl,
    @ignoreParam Dio? refreshDio,
  }) : auth = auth ??
            ApiAuth(
              scheme: const BearerScheme(),
              tokens: SessionTokenSource(_storage),
              refresh: TokenRefreshConfig(),
            ) {
    _refreshDio = refreshDio ??
        Dio(
          BaseOptions(
            baseUrl: refreshBaseUrl ?? AppEnv.api.baseUrl(),
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Accept': 'application/json'},
            receiveDataWhenStatusError: true,
          ),
        );
  }

  CoreAuthInterceptor.none(
    this._storage, {
    Dio? refreshDio,
  }) : auth = null {
    _refreshDio = refreshDio ?? Dio();
  }

  Dio get refreshDio => _refreshDio;

  /// Attaches an additional [Interceptor] to the refresh-token Dio instance.
  void addRefreshInterceptor(Interceptor interceptor) {
    _refreshDio.interceptors.add(interceptor);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final currentAuth = auth;
    if (currentAuth != null) {
      final token = currentAuth.tokens.current;
      final language = _storage.language;

      if (token.isNotEmpty) {
        currentAuth.scheme.apply(options, token);
      }

      if (language.isNotEmpty) {
        options.headers['Accept-Language'] = language;
      }
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final currentAuth = auth;
    if (currentAuth == null || !currentAuth.isUnauthorized(err)) {
      return super.onError(err, handler);
    }

    final path = err.requestOptions.path;
    final refreshEndpoint =
        currentAuth.refresh?.endpoint ?? AppEnv.api.refreshTokenEndpoint;
    final isAuthEndpoint = isAuthEndpointPath(
      path,
      refreshEndpoint: refreshEndpoint,
    );

    if (isAuthEndpoint) {
      // Wrong credentials on login — let the Bloc handle the error normally.
      return super.onError(err, handler);
    }

    final refreshConfig = currentAuth.refresh;
    if (refreshConfig == null) {
      // No refresh configuration (e.g. static token) → cannot refresh.
      return super.onError(err, handler);
    }

    // Protected endpoint got unauthorized response — attempt to refresh the token.
    final refreshToken = _storage.refreshToken;

    if (refreshToken.isEmpty) {
      // No refresh token available → logout immediately.
      _handleSessionExpired();
      return super.onError(err, handler);
    }

    final result = await _refreshAccessToken(refreshToken, refreshConfig);

    switch (result) {
      case RefreshResult.success:
        try {
          final retryOptions = err.requestOptions;
          final newToken = currentAuth.tokens.current;
          if (newToken.isNotEmpty) {
            currentAuth.scheme.apply(retryOptions, newToken);
          }
          final retryResponse = await _refreshDio.fetch(retryOptions);
          return handler.resolve(retryResponse);
        } catch (e) {
          if (e is DioException) {
            return super.onError(e, handler);
          }
          return super.onError(err, handler);
        }

      case RefreshResult.invalidToken:
        _handleSessionExpired();
        return super.onError(err, handler);

      case RefreshResult.transientFailure:
        // Transient network error or 5xx: keep session intact, do not logout.
        return super.onError(err, handler);
    }
  }

  /// Calls the refresh-token endpoint and saves new tokens to storage.
  Future<RefreshResult> _refreshAccessToken(
    String refreshToken,
    TokenRefreshConfig refreshConfig,
  ) async {
    if (_refreshCompleter != null) {
      // If another request is already refreshing, wait for it.
      return _refreshCompleter!.future;
    }

    final completer = Completer<RefreshResult>();
    _refreshCompleter = completer;

    try {
      final response = await _refreshDio.post(
        refreshConfig.endpoint,
        data: refreshConfig.requestBody(refreshToken),
      );

      final tokens = refreshConfig.parse(response.data);
      final newAccessToken = tokens.accessToken;
      final newRefreshToken = tokens.refreshToken;

      if (newAccessToken == null || newAccessToken.isEmpty) {
        completer.complete(RefreshResult.invalidToken);
        return RefreshResult.invalidToken;
      }

      // Persist the new tokens.
      _storage.accessToken = newAccessToken;
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        _storage.refreshToken = newRefreshToken;
      }

      completer.complete(RefreshResult.success);
      return RefreshResult.success;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 400 || statusCode == 401 || statusCode == 403) {
        completer.complete(RefreshResult.invalidToken);
        return RefreshResult.invalidToken;
      } else {
        completer.complete(RefreshResult.transientFailure);
        return RefreshResult.transientFailure;
      }
    } catch (_) {
      completer.complete(RefreshResult.transientFailure);
      return RefreshResult.transientFailure;
    } finally {
      _refreshCompleter = null;
    }
  }

  void _handleSessionExpired() {
    _storage.logout();
    SessionEventBus.instance.emit(SessionExpired());
  }
}
