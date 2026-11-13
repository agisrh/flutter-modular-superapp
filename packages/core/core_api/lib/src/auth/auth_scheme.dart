import 'package:dio/dio.dart';

/// Strategy for attaching an authentication token to outgoing HTTP requests.
abstract class AuthScheme {
  const AuthScheme();

  /// Applies [token] to [options].
  ///
  /// If [token] is empty, no authentication header or parameter should be attached.
  void apply(RequestOptions options, String token);
}

/// Standard Bearer token authentication scheme (`Authorization: Bearer <token>`).
class BearerScheme extends AuthScheme {
  const BearerScheme();

  @override
  void apply(RequestOptions options, String token) {
    if (token.isEmpty) return;
    options.headers['Authorization'] = 'Bearer $token';
  }
}

/// Custom header authentication scheme (e.g., `X-Auth-Token: <token>` or `Authorization: Token <token>`).
class HeaderScheme extends AuthScheme {
  const HeaderScheme(this.name, {this.prefix = ''});

  final String name;
  final String prefix;

  @override
  void apply(RequestOptions options, String token) {
    if (token.isEmpty) return;
    final value = prefix.isEmpty
        ? token
        : (prefix.endsWith(' ') ? '$prefix$token' : '$prefix $token');
    options.headers[name] = value;
  }
}
