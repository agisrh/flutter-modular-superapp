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
      username: params.username,
      password: params.password,
      expiresInMins: params.expiresInMins,
    );
  }
}

class LoginParams extends Equatable {
  final String username;
  final String password;
  final int? expiresInMins;

  const LoginParams({
    required this.username,
    required this.password,
    this.expiresInMins = 60,
  });

  @override
  List<Object?> get props => [username, password, expiresInMins];
}
