import '../envelope/api_envelope.dart';

/// Validation or field-level error detail returned inside error envelopes.
class ApiFieldError {
  const ApiFieldError({
    required this.field,
    required this.code,
    required this.message,
  });

  final String field;
  final String code;
  final String message;

  factory ApiFieldError.fromJson(Map<String, dynamic> json) {
    return ApiFieldError(
      field: json['field'] as String? ?? '',
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

/// Pagination metadata returned under `data.pagination` on list endpoints.
class ApiPagination {
  const ApiPagination({
    required this.page,
    required this.size,
    required this.totalItems,
    required this.totalPages,
    required this.hasNext,
  });

  final int page;
  final int size;
  final int totalItems;
  final int totalPages;
  final bool hasNext;

  factory ApiPagination.fromJson(Map<String, dynamic> json) {
    return ApiPagination(
      page: (json['page'] as num?)?.toInt() ?? 1,
      size: (json['size'] as num?)?.toInt() ?? 20,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      hasNext: json['hasNext'] as bool? ?? false,
    );
  }
}

/// Standardized Spring Boot API response envelope:
/// `{ "success": bool, "code": String, "message": String, "data": ..., "errors": [...], "meta": {...} }`.
class ApiResponse {
  const ApiResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
    this.errors = const [],
    this.meta,
  });

  final bool success;
  final String code;
  final String message;
  final dynamic data;
  final List<ApiFieldError> errors;
  final Map<String, dynamic>? meta;

  factory ApiResponse.fromJson(Map<String, dynamic> json, {int? statusCode}) {
    final envelope = ApiEnvelopes.current;
    final rawMeta = json['meta'];
    return ApiResponse(
      success: envelope.isSuccess(json, statusCode: statusCode),
      code: envelope.errorCode(json) ?? '',
      message: envelope.message(json) ?? '',
      data: envelope.data(json),
      errors: envelope.fieldErrors(json),
      meta: rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : null,
    );
  }

  /// Extracts `data` as a `Map<String, dynamic>` using the active [ApiEnvelope],
  /// falling back to [body] if already unwrapped.
  static Map<String, dynamic> unwrapMap(dynamic body) {
    if (body is! Map) return const {};
    final extracted = ApiEnvelopes.current.data(body);
    if (extracted is Map) {
      return Map<String, dynamic>.from(extracted);
    }
    return Map<String, dynamic>.from(body);
  }

  /// Extracts a list of map items using the active [ApiEnvelope].
  static List<Map<String, dynamic>> unwrapItems(dynamic body) {
    return ApiEnvelopes.current.items(body);
  }

  /// Extracts pagination metadata using the active [ApiEnvelope].
  static ApiPagination? unwrapPagination(dynamic body) {
    return ApiEnvelopes.current.pagination(body);
  }
}

