import 'package:demo_mode/src/core/mock_api_registry.dart';
import 'package:dio/dio.dart';

/// Intercepts Dio requests when enabled and resolves them from
/// [MockApiRegistry] without requiring network access or a local mock server.
class MockApiInterceptor extends Interceptor {
  MockApiInterceptor(
    this._registry, {
    this.isEnabled = true,
    this.defaultDelay = const Duration(milliseconds: 300),
  });

  final MockApiRegistry _registry;

  /// Controls whether requests are intercepted or passed directly to network.
  final bool isEnabled;

  /// Default latency applied when a [MockApiResponse] does not set `delay`.
  final Duration defaultDelay;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!isEnabled) {
      handler.next(options);
      return;
    }

    final normalizedPath = MockApiRegistry.normalizePath(options.path);
    final mockHandler = _registry.match(options.method, normalizedPath);
    if (mockHandler == null) {
      handler.next(options);
      return;
    }

    final request = MockApiRequest(
      method: options.method.toUpperCase(),
      path: normalizedPath,
      queryParameters:
          Map<String, dynamic>.unmodifiable(options.queryParameters),
      headers: Map<String, dynamic>.unmodifiable(options.headers),
      data: options.data,
    );

    final MockApiResponse? mockResponse;
    try {
      mockResponse = await mockHandler(request);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          message: error.toString(),
        ),
        true,
      );
      return;
    }

    if (mockResponse == null) {
      handler.next(options);
      return;
    }

    final delay = mockResponse.delay ?? defaultDelay;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final responseHeaders = <String, List<String>>{
      for (final entry in mockResponse.headers.entries)
        entry.key: List<String>.of(entry.value),
    };
    final hasContentType = responseHeaders.keys.any(
      (key) => key.toLowerCase() == Headers.contentTypeHeader,
    );
    if (!hasContentType) {
      responseHeaders[Headers.contentTypeHeader] = [Headers.jsonContentType];
    }

    final response = Response<dynamic>(
      requestOptions: options,
      statusCode: mockResponse.statusCode,
      statusMessage: mockResponse.statusMessage,
      data: mockResponse.data,
      headers: Headers.fromMap(responseHeaders),
    );

    if (mockResponse.isSuccess) {
      handler.resolve(response, true);
      return;
    }

    handler.reject(
      DioException.badResponse(
        statusCode: mockResponse.statusCode,
        requestOptions: options,
        response: response,
      ),
      true,
    );
  }
}
