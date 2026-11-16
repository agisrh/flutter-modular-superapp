import 'mock_api_registry.dart';

/// Contract for constructing mock API responses according to the active API envelope format.
abstract class DemoEnvelope {
  const DemoEnvelope();

  static DemoEnvelope _current = const StandardDemoEnvelope();

  /// The active [DemoEnvelope] builder.
  static DemoEnvelope get current => _current;

  /// Changes the active [DemoEnvelope] builder.
  static void use(DemoEnvelope envelope) {
    _current = envelope;
  }

  /// Resets to default [StandardDemoEnvelope].
  static void reset() {
    _current = const StandardDemoEnvelope();
  }

  /// Convenience wrapper producing a 200 OK [MockApiResponse] with the active envelope.
  static MockApiResponse ok(
    dynamic data, {
    String message = 'OK',
    String code = 'OK',
    Map<String, dynamic>? meta,
    Duration? delay,
  }) =>
      _current.wrapOk(
        data,
        message: message,
        code: code,
        meta: meta,
        delay: delay,
      );

  /// Convenience wrapper producing an error [MockApiResponse] with the active envelope.
  static MockApiResponse error({
    required int statusCode,
    required String code,
    required String message,
    String? statusMessage,
    List<Map<String, dynamic>> errors = const [],
    Map<String, dynamic>? meta,
    Duration? delay,
  }) =>
      _current.wrapError(
        statusCode: statusCode,
        code: code,
        message: message,
        statusMessage: statusMessage,
        errors: errors,
        meta: meta,
        delay: delay,
      );

  /// Wraps [data] in a successful response.
  MockApiResponse wrapOk(
    dynamic data, {
    String message = 'OK',
    String code = 'OK',
    Map<String, dynamic>? meta,
    Duration? delay,
  });

  /// Wraps error details in an error response.
  MockApiResponse wrapError({
    required int statusCode,
    required String code,
    required String message,
    String? statusMessage,
    List<Map<String, dynamic>> errors = const [],
    Map<String, dynamic>? meta,
    Duration? delay,
  });
}

/// Standard envelope builder producing:
/// `{ "success": bool, "code": String, "message": String, "data": ..., "errors": [...], "meta": {...} }`.
class StandardDemoEnvelope extends DemoEnvelope {
  const StandardDemoEnvelope();

  @override
  MockApiResponse wrapOk(
    dynamic data, {
    String message = 'OK',
    String code = 'OK',
    Map<String, dynamic>? meta,
    Duration? delay,
  }) {
    final payload = <String, dynamic>{
      'success': true,
      'code': code,
      'message': message,
      'data': data,
      'meta': <String, dynamic>{
        'requestId': 'demo-req-${DateTime.now().millisecondsSinceEpoch}',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        if (meta != null) ...meta,
      },
    };
    return MockApiResponse.ok(payload, delay: delay);
  }

  @override
  MockApiResponse wrapError({
    required int statusCode,
    required String code,
    required String message,
    String? statusMessage,
    List<Map<String, dynamic>> errors = const [],
    Map<String, dynamic>? meta,
    Duration? delay,
  }) {
    final payload = <String, dynamic>{
      'success': false,
      'code': code,
      'message': message,
      if (errors.isNotEmpty || statusCode == 400) 'errors': errors,
      'meta': <String, dynamic>{
        'requestId': 'demo-err-$statusCode',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        if (meta != null) ...meta,
      },
    };
    return MockApiResponse.error(
      statusCode: statusCode,
      statusMessage: statusMessage ?? _defaultStatusMessage(statusCode),
      data: payload,
      delay: delay,
    );
  }

  static String _defaultStatusMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad Request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not Found';
      case 500:
        return 'Internal Server Error';
      default:
        return 'Error';
    }
  }
}

/// Raw envelope builder returning unwrapped [data] directly on success,
/// and plain error maps with `code` and `message` on error.
class RawDemoEnvelope extends DemoEnvelope {
  const RawDemoEnvelope();

  @override
  MockApiResponse wrapOk(
    dynamic data, {
    String message = 'OK',
    String code = 'OK',
    Map<String, dynamic>? meta,
    Duration? delay,
  }) {
    return MockApiResponse.ok(data, delay: delay);
  }

  @override
  MockApiResponse wrapError({
    required int statusCode,
    required String code,
    required String message,
    String? statusMessage,
    List<Map<String, dynamic>> errors = const [],
    Map<String, dynamic>? meta,
    Duration? delay,
  }) {
    final payload = <String, dynamic>{
      'code': code,
      'message': message,
      if (errors.isNotEmpty) 'errors': errors,
    };
    return MockApiResponse.error(
      statusCode: statusCode,
      statusMessage: statusMessage ??
          (statusCode >= 500 ? 'Internal Server Error' : 'Client Error'),
      data: payload,
      delay: delay,
    );
  }
}
