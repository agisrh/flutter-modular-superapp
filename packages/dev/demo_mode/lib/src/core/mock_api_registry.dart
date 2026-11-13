import 'dart:async';

/// Normalized HTTP request metadata passed to a [MockApiHandler].
class MockApiRequest {
  const MockApiRequest({
    required this.method,
    required this.path,
    this.queryParameters = const {},
    this.headers = const {},
    this.data,
  });

  /// Uppercase HTTP method (e.g. `GET`, `POST`).
  final String method;

  /// Normalized request path without leading or trailing slashes.
  final String path;

  /// Query parameters attached to the request.
  final Map<String, dynamic> queryParameters;

  /// Request headers attached prior to interception (e.g. `Authorization`).
  final Map<String, dynamic> headers;

  /// Parsed request payload (usually a `Map<String, dynamic>` or `FormData`).
  final dynamic data;
}

/// Simulated HTTP response returned by a [MockApiHandler].
class MockApiResponse {
  const MockApiResponse({
    this.statusCode = 200,
    this.data,
    this.headers = const {},
    this.statusMessage,
    this.delay,
  });

  /// Convenience factory for a `200 OK` JSON response.
  factory MockApiResponse.ok(
    dynamic data, {
    Duration? delay,
    Map<String, List<String>> headers = const {},
  }) {
    return MockApiResponse(
      statusCode: 200,
      data: data,
      headers: headers,
      statusMessage: 'OK',
      delay: delay,
    );
  }

  /// Convenience factory for simulated `4xx` / `5xx` error responses.
  factory MockApiResponse.error({
    int statusCode = 500,
    dynamic data,
    String? statusMessage,
    Duration? delay,
    Map<String, List<String>> headers = const {},
  }) {
    return MockApiResponse(
      statusCode: statusCode,
      data: data,
      statusMessage: statusMessage,
      headers: headers,
      delay: delay,
    );
  }

  final int statusCode;
  final dynamic data;
  final Map<String, List<String>> headers;
  final String? statusMessage;

  /// Optional per-response delay overriding [MockApiInterceptor]'s default.
  final Duration? delay;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Handler producing a [MockApiResponse], or `null` to fall through to network.
typedef MockApiHandler = FutureOr<MockApiResponse?> Function(
  MockApiRequest request,
);

/// Declarative mock route definition registered into [MockApiRegistry].
class MockApiRoute {
  const MockApiRoute({
    required this.method,
    required this.path,
    required this.handler,
  });

  final String method;
  final String path;
  final MockApiHandler handler;
}

/// Central in-memory registry of mocked API routes used in demo mode.
class MockApiRegistry {
  MockApiRegistry([Iterable<MockApiRoute> initialRoutes = const []]) {
    registerAll(initialRoutes);
  }

  final Map<String, MockApiHandler> _routes = {};

  /// Normalizes paths by stripping scheme/authority/query and outer slashes.
  static String normalizePath(String rawPath) {
    var path = rawPath.trim();
    final uri = Uri.tryParse(path);
    if (uri != null && (uri.hasScheme || uri.hasQuery)) {
      path = uri.path;
    }
    return path.replaceAll(RegExp(r'^/+|/+$'), '');
  }

  static String _routeKey(String method, String path) {
    return '${method.trim().toUpperCase()} ${normalizePath(path)}';
  }

  /// Registers or replaces a mock [handler] for [method] and [path].
  void register(String method, String path, MockApiHandler handler) {
    _routes[_routeKey(method, path)] = handler;
  }

  /// Registers multiple [routes] in order.
  void registerAll(Iterable<MockApiRoute> routes) {
    for (final route in routes) {
      register(route.method, route.path, route.handler);
    }
  }

  /// Removes a mock handler so requests fall through to the real backend.
  void unregister(String method, String path) {
    _routes.remove(_routeKey(method, path));
  }

  /// Removes all registered mock handlers.
  void clear() {
    _routes.clear();
  }

  /// Returns `true` if a mock handler is registered for [method] and [path].
  bool contains(String method, String path) {
    return _routes.containsKey(_routeKey(method, path));
  }

  /// Looks up the mock handler matching [method] and [path], if any.
  MockApiHandler? match(String method, String path) {
    return _routes[_routeKey(method, path)];
  }
}

