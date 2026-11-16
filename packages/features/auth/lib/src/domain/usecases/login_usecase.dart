import 'package:core_api/core_api.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repositories/auth_repository.dart';

@lazySingleton
class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) {
    return _repository.login(
      identifier: params.identifier,
      password: params.password,
    );
  }
}

class LoginParams extends Equatable {
  final String identifier;
  final String password;

  const LoginParams({
    required this.identifier,
    required this.password,
  });

  @override
  List<Object?> get props => [
        identifier,
        password,
      ];
}
