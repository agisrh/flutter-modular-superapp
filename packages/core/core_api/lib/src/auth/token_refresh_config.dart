import 'package:core_api/src/envelope/api_envelope.dart';
import 'package:core_api/src/models/api_response.dart';
import 'package:core_config/core_config.dart';
import 'package:dio/dio.dart';

/// Set of refreshed tokens parsed from a refresh response.
class AuthTokens {
  const AuthTokens({
    this.accessToken,
    this.refreshToken,
  });

  final String? accessToken;
  final String? refreshToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthTokens &&
          runtimeType == other.runtimeType &&
          accessToken == other.accessToken &&
          refreshToken == other.refreshToken;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);

  @override
  String toString() =>
      'AuthTokens(accessToken: $accessToken, refreshToken: $refreshToken)';
}

/// Configuration for refreshing expired authentication tokens.
class TokenRefreshConfig {
  TokenRefreshConfig({
    String? endpoint,
    Map<String, dynamic> Function(String refreshToken)? requestBody,
    AuthTokens Function(dynamic response)? parse,
  })  : endpoint = endpoint ?? AppEnv.api.refreshTokenEndpoint,
        requestBody = requestBody ?? _defaultRequestBody,
        parse = parse ?? _defaultParse;

  /// The endpoint path for refreshing tokens (default: [AppEnv.api.refreshTokenEndpoint]).
  final String endpoint;

  /// Builds the request payload for the refresh call.
  final Map<String, dynamic> Function(String refreshToken) requestBody;

  /// Parses the response to extract new access and refresh tokens.
  final AuthTokens Function(dynamic response) parse;

  static Map<String, dynamic> _defaultRequestBody(String refreshToken) => {
        'refreshToken': refreshToken,
      };

  static AuthTokens _defaultParse(dynamic response) {
    final data = response is Response ? response.data : response;
    final rawPayload = ApiEnvelopes.current.data(data);
    final payload = rawPayload is Map
        ? Map<String, dynamic>.from(rawPayload)
        : ApiResponse.unwrapMap(data);
    final newAccessToken =
        (payload['accessToken'] as String?) ?? (payload['token'] as String?);
    final newRefreshToken = payload['refreshToken'] as String?;
    return AuthTokens(
      accessToken: newAccessToken,
      refreshToken: newRefreshToken,
    );
  }
}
