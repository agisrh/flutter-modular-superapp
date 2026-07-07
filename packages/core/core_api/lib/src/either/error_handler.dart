import 'failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio_api_services/dio_api_services.dart';

/// A utility to handle API exceptions and convert them into [Failure] objects.
class ErrorHandler {
  /// Converts an [Exception] or [Error] into a [Failure] wrapped in a [Left].
  static Left<Failure, T> handle<T>(dynamic error) {
    if (error is ServerResponseException) {
      // Prioritize the message from the server response body if available.
      final serverMsg = error.data is Map ? error.data['message'] as String? : null;
      final message = serverMsg ?? error.message;

      if (error.statusCode == 401) {
        return Left(AuthFailure(message, statusCode: error.statusCode));
      }
      return Left(ServerFailure(
        message,
        statusCode: error.statusCode,
        data: error.data,
      ));
    }

    if (error is NoInternetException) {
      return const Left(NetworkFailure());
    }

    if (error is ApiException) {
      return Left(UnknownFailure(error.message));
    }

    return Left(UnknownFailure(error.toString()));
  }
}
