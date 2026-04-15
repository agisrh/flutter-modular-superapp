import 'package:core_api/core_api.dart';
import 'package:injectable/injectable.dart';
import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repositories/auth_repository.dart';
import 'package:auth/src/data/datasources/auth_remote_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
    int? expiresInMins,
  }) async {
    try {
      final userModel = await _remoteDataSource.login(
        username: username,
        password: password,
        expiresInMins: expiresInMins,
      );

      return Right(userModel);
    } catch (e) {
      return ErrorHandler.handle(e);
    }
  }
}
