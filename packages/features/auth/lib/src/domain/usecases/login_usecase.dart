import 'package:core_api/core_api.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:auth/src/data/models/device_model.dart';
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
      fcmToken: params.fcmToken,
      refreshToken: params.refreshToken,
      deviceInfo: params.deviceInfo,
    );
  }
}

class LoginParams extends Equatable {
  final String username;
  final String password;
  final String fcmToken;
  final String refreshToken;
  final DeviceModel deviceInfo;

  const LoginParams({
    required this.username,
    required this.password,
    required this.fcmToken,
    required this.refreshToken,
    required this.deviceInfo,
  });

  @override
  List<Object?> get props => [username, password, fcmToken, refreshToken, deviceInfo];
}
