import 'package:core_api/core_api.dart';
import 'package:injectable/injectable.dart';
import 'package:auth/src/data/models/user_model.dart';

/// [AuthRemoteDataSource] defines the contract for authentication-related
/// network operations.
abstract class AuthRemoteDataSource {
  /// Authenticates a user with [username] and [password].
  ///
  /// Returns a [UserModel] if successful, throws an exception otherwise.
  Future<UserModel> login({
    required String username,
    required String password,
    int? expiresInMins = 60,
  });
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final CoreApiService _apiService;

  AuthRemoteDataSourceImpl(this._apiService);

  @override
  Future<UserModel> login({
    required String username,
    required String password,
    int? expiresInMins = 60,
  }) async {
    final response = await _apiService.call(
      'auth/login',
      method: MethodRequest.POST,
      logRequestBody: true,
      request: {
        'username': username,
        'password': password,
        'expiresInMins': expiresInMins,
      },
    );

    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }
}
