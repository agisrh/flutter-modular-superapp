import 'package:equatable/equatable.dart';

/// Base class for all failures in the application.
/// 
/// Failures are used at the domain and presentation layers to represent 
/// error states without using exceptions.
abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];

  @override
  String toString() => 'Failure(message: $message, statusCode: $statusCode)';
}

/// Represents failures related to server responses (e.g., 500, 404).
class ServerFailure extends Failure {
  final dynamic data;
  const ServerFailure(super.message, {super.statusCode, this.data});

  @override
  List<Object?> get props => [message, statusCode, data];
}

/// Represents failures related to network connectivity.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = "No internet connection"]);
}

/// Represents authentication-related failures (e.g., 401).
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.statusCode});
}

/// A generic failure for unexpected errors.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
