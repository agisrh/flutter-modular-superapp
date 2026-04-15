/// Base class for all technical exceptions in the application layer.
///
/// Exceptions are intended to be thrown and caught within the data layer.
/// They should be converted to [Failure] objects before reaching the domain layer.
abstract class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() =>
      'AppException(message: $message, statusCode: $statusCode)';
}

/// Thrown when local storage or cache operations fail.
class CacheException extends AppException {
  const CacheException(super.message, {super.statusCode});
}

/// Thrown during data validation or mapping (e.g., JSON parsing).
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Thrown when an operation is performed while the device is offline.
class NoConnectionException extends AppException {
  const NoConnectionException([super.message = "No internet connection"]);
}
