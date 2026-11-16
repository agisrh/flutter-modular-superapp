import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';

import 'api_auth_spec_mapper.dart';
import 'auth_scheme.dart';
import 'token_refresh_config.dart';
import 'token_source.dart';

typedef IsUnauthorizedPredicate = bool Function(DioException error);

/// Default predicate identifying whether an error indicates an expired or unauthorized session.
bool defaultIsUnauthorized(DioException error) =>
    error.response?.statusCode == 401;

/// Complete authentication strategy configuration for an API client.
class ApiAuth {
  ApiAuth({
    this.scheme = const BearerScheme(),
    required this.tokens,
    this.isUnauthorized = defaultIsUnauthorized,
    this.refresh,
  });

  /// The scheme used to apply tokens to requests.
  final AuthScheme scheme;

  /// The source supplying current token values.
  final TokenSource tokens;

  /// Predicate determining whether an error represents an unauthorized response.
  final IsUnauthorizedPredicate isUnauthorized;

  /// Optional configuration for refreshing tokens when unauthorized.
  /// Static tokens have no refresh configuration.
  final TokenRefreshConfig? refresh;

  /// Creates a session-based [ApiAuth] using [AppStorage].
  factory ApiAuth.session(
    AppStorage storage, {
    AuthScheme scheme = const BearerScheme(),
    TokenRefreshConfig? refresh,
    IsUnauthorizedPredicate? isUnauthorized,
  }) {
    return ApiAuth(
      scheme: scheme,
      tokens: SessionTokenSource(storage),
      refresh: refresh ?? TokenRefreshConfig(),
      isUnauthorized: isUnauthorized ?? defaultIsUnauthorized,
    );
  }

  /// Creates a static token [ApiAuth] (without refresh).
  factory ApiAuth.staticToken(
    String token, {
    AuthScheme scheme = const BearerScheme(),
    IsUnauthorizedPredicate? isUnauthorized,
  }) {
    return ApiAuth(
      scheme: scheme,
      tokens: StaticTokenSource(token),
      refresh: null,
      isUnauthorized: isUnauthorized ?? defaultIsUnauthorized,
    );
  }

  /// Maps an [ApiAuthSpec] into a concrete [ApiAuth], or returns `null` for none.
  static ApiAuth? fromSpec(ApiAuthSpec spec, AppStorage storage) =>
      apiAuthFromSpec(spec, storage);
}
