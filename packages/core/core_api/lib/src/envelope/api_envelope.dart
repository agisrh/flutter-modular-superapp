import '../models/api_response.dart';

/// Contract defining how API response bodies are unwrapped and interpreted.
///
/// Implement this to support project-specific backend response envelope structures
/// (e.g. Spring Boot `{success, code, data}`, plain REST bodies, or custom formats).
abstract class ApiEnvelope {
  const ApiEnvelope();

  /// Determines whether the response indicates success.
  ///
  /// [body] is the decoded response payload (usually a Map, List, or primitive).
  /// [statusCode] is the HTTP status code when available.
  bool isSuccess(dynamic body, {int? statusCode});

  /// Extracts the inner data payload from [body].
  dynamic data(dynamic body);

  /// Extracts a list of Map items from [body].
  List<Map<String, dynamic>> items(dynamic body);

  /// Extracts pagination metadata from [body], or returns `null` if absent.
  ApiPagination? pagination(dynamic body);

  /// Extracts the human-readable message from [body].
  String? message(dynamic body);

  /// Extracts the machine-readable error or status code from [body].
  String? errorCode(dynamic body);

  /// Extracts field validation errors from [body].
  List<ApiFieldError> fieldErrors(dynamic body);
}

/// Standard Spring Boot envelope used by default:
/// `{ "success": bool, "code": String, "message": String, "data": ..., "errors": [...], "meta": {...} }`.
class StandardEnvelope extends ApiEnvelope {
  const StandardEnvelope();

  @override
  bool isSuccess(dynamic body, {int? statusCode}) {
    if (body is Map) {
      final success = body['success'];
      if (success is bool) return success;
    }
    if (statusCode != null) {
      return statusCode >= 200 && statusCode < 300;
    }
    return false;
  }

  @override
  dynamic data(dynamic body) {
    if (body is! Map) return body;
    final map = Map<String, dynamic>.from(body);
    if (map.containsKey('data')) {
      return map['data'];
    }
    return map;
  }

  @override
  List<Map<String, dynamic>> items(dynamic body) {
    if (body is List) {
      return body
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (body is! Map) return const [];

    final inner = data(body);
    if (inner is List) {
      return inner
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    final dataMap = inner is Map
        ? Map<String, dynamic>.from(inner)
        : const <String, dynamic>{};
    final rawItems = dataMap['items'] ?? dataMap['modules'] ?? body['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  ApiPagination? pagination(dynamic body) {
    if (body is! Map) return null;
    final inner = data(body);
    final dataMap = inner is Map
        ? Map<String, dynamic>.from(inner)
        : const <String, dynamic>{};
    final rawPagination = dataMap['pagination'] ??
        (body['meta'] is Map ? body['meta']['pagination'] : null) ??
        body['pagination'];
    if (rawPagination is! Map) return null;
    return ApiPagination.fromJson(Map<String, dynamic>.from(rawPagination));
  }

  @override
  String? message(dynamic body) {
    if (body is! Map) return null;
    final msg = body['message'];
    return msg is String ? msg : null;
  }

  @override
  String? errorCode(dynamic body) {
    if (body is! Map) return null;
    final code = body['code'] ?? body['errorCode'];
    if (code is String) return code;
    if (code is num) return code.toString();
    return null;
  }

  @override
  List<ApiFieldError> fieldErrors(dynamic body) {
    if (body is! Map) return const [];
    final rawErrors = body['errors'];
    if (rawErrors is! List) return const [];
    return rawErrors
        .whereType<Map>()
        .map((e) => ApiFieldError.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

/// Raw envelope where the HTTP body is directly the data payload.
///
/// Success is determined by HTTP status code (`200-299`).
/// Error messages and codes are read from `message` and `code` keys when present.
class RawEnvelope extends ApiEnvelope {
  const RawEnvelope();

  @override
  bool isSuccess(dynamic body, {int? statusCode}) {
    if (statusCode != null) {
      return statusCode >= 200 && statusCode < 300;
    }
    if (body is Map && body['success'] is bool) {
      return body['success'] as bool;
    }
    return true;
  }

  @override
  dynamic data(dynamic body) => body;

  @override
  List<Map<String, dynamic>> items(dynamic body) {
    if (body is List) {
      return body
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (body is! Map) return const [];

    final rawItems = body['items'] ?? body['data'];
    if (rawItems is List) {
      return rawItems
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const [];
  }

  @override
  ApiPagination? pagination(dynamic body) {
    if (body is! Map) return null;
    final rawPagination = body['pagination'];
    if (rawPagination is! Map) return null;
    return ApiPagination.fromJson(Map<String, dynamic>.from(rawPagination));
  }

  @override
  String? message(dynamic body) {
    if (body is! Map) return null;
    final msg = body['message'] ?? body['error'] ?? body['msg'];
    return msg is String ? msg : null;
  }

  @override
  String? errorCode(dynamic body) {
    if (body is! Map) return null;
    final code = body['code'] ?? body['errorCode'];
    if (code is String) return code;
    if (code is num) return code.toString();
    final status = body['status'];
    if (status is String) return status;
    return null;
  }

  @override
  List<ApiFieldError> fieldErrors(dynamic body) {
    if (body is! Map) return const [];
    final rawErrors = body['errors'];
    if (rawErrors is! List) return const [];
    return rawErrors
        .whereType<Map>()
        .map((e) => ApiFieldError.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

/// Global registry for the active [ApiEnvelope].
///
/// Configure once at application startup in `configureDependencies` via
/// [ApiEnvelopes.use].
abstract final class ApiEnvelopes {
  static ApiEnvelope _current = const StandardEnvelope();

  /// The active [ApiEnvelope] implementation.
  static ApiEnvelope get current => _current;

  /// Sets the active [ApiEnvelope].
  static void use(ApiEnvelope envelope) {
    _current = envelope;
  }

  /// Resets to default [StandardEnvelope].
  static void reset() {
    _current = const StandardEnvelope();
  }
}
