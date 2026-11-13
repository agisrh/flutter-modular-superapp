import '../envelope/api_envelope.dart';
import 'failure.dart';
import 'package:dartz/dartz.dart';
import 'package:tecta_inspector/tecta_inspector.dart';

/// A utility to handle API exceptions and convert them into [Failure] objects.
class ErrorHandler {
  /// Converts an [Exception] or [Error] into a [Failure] wrapped in a [Left].
  static Left<Failure, T> handle<T>(dynamic error) {
    if (error is ServerResponseException) {
      // Prioritize message & machine-readable code from server envelope.
      final serverMsg = ApiEnvelopes.current.message(error.data);
      final errorCode = ApiEnvelopes.current.errorCode(error.data);
      final message = (serverMsg != null && serverMsg.isNotEmpty)
          ? serverMsg
          : error.message;

      if (error.statusCode == 401) {
        return Left(
          AuthFailure(
            message,
            statusCode: error.statusCode,
            errorCode: errorCode,
          ),
        );
      }
      return Left(
        ServerFailure(
          message,
          statusCode: error.statusCode,
          errorCode: errorCode,
          data: error.data,
        ),
      );
    }

    if (error is NoInternetException) {
      return const Left(NetworkFailure());
    }

    if (error is TcHttpException) {
      return Left(UnknownFailure(error.message));
    }

    return Left(UnknownFailure(error.toString()));
  }
}
