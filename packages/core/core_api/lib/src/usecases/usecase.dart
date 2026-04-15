import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:core_api/src/either/failure.dart';

/// Base class for all UseCases.
///
/// [Type] is the type of the result returned upon success.
/// [Params] is the parameter class to be passed to the UseCase.
///
/// Returns a [Future] containing an [Either] with:
/// - [Failure] on the left side (Error)
/// - [Type] on the right side (Success Data)
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// A simple class for UseCases that do not require any parameters.
class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}
