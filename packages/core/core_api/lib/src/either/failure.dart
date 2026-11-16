import 'package:equatable/equatable.dart';

/// Base class for all failures in the application.
///
/// Failures are used at the domain and presentation layers to represent
/// error states without using exceptions.
abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;
  final String? errorCode;

  const Failure(this.message, {this.statusCode, this.errorCode});

  @override
  List<Object?> get props => [message, statusCode, errorCode];

  @override
  String toString() =>
      'Failure(message: $message, statusCode: $statusCode, errorCode: $errorCode)';
}

/// Represents failures related to server responses (e.g., 500, 404).
class ServerFailure extends Failure {
  final dynamic data;
  const ServerFailure(
    super.message, {
    super.statusCode,
    super.errorCode,
    this.data,
  });

  @override
  List<Object?> get props => [message, statusCode, errorCode, data];
}

/// Represents failures related to network connectivity.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = "No internet connection"]);
}

/// Represents authentication-related failures (e.g., 401).
class AuthFailure extends Failure {
  const AuthFailure(
    super.message, {
    super.statusCode,
    super.errorCode,
  });
}

/// A generic failure for unexpected errors.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
