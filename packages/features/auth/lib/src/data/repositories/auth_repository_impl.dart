import 'package:core_api/core_api.dart';
import 'package:injectable/injectable.dart';
import 'package:core_storage/core_storage.dart';
import 'package:auth/src/domain/auth_error_codes.dart';
import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repositories/auth_repository.dart';
import 'package:auth/src/data/datasources/auth_remote_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AppStorage _appStorage;

  AuthRepositoryImpl(this._remoteDataSource, this._appStorage);

  @override
  Future<Either<Failure, UserEntity>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final userModel = await _remoteDataSource.login(
        identifier: identifier,
        password: password,
      );

      if (userModel.accessToken.isEmpty) {
        return const Left(
          AuthFailure(
            'Login response did not include an access token.',
            errorCode: AuthErrorCodes.emptyAccessToken,
          ),
        );
      }

      // Save tokens to Secure Storage
      _appStorage.accessToken = userModel.accessToken;
      _appStorage.refreshToken = userModel.refreshToken;

      return Right(userModel);
    } catch (e) {
      return ErrorHandler.handle(e);
    }
  }

  @override
  Future<void> logout() async {
    await _appStorage.logout();
  }
}
