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
  }) async {
    final response = await _apiService.call(
      'api/v1/auth/login',
      method: MethodRequest.POST,
      logRequestUrl: false,
      logRequestHeader: false,
      logRequestBody: false,
      logResponseBody: true,
      request: {
        "username": username,
        "password": password,
      },
    );

    final payload = ApiEnvelopes.current.data(response.data);
    final dataMap = payload is Map
        ? Map<String, dynamic>.from(payload)
        : ApiResponse.unwrapMap(response.data);

    return UserModel.fromJson(dataMap);
  }
}
