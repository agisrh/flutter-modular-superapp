import 'package:core_api/core_api.dart';
import 'package:injectable/injectable.dart';
import 'package:auth/src/data/models/user_model.dart';
import 'package:auth/src/data/models/device_model.dart';

/// [AuthRemoteDataSource] defines the contract for authentication-related
/// network operations.
abstract class AuthRemoteDataSource {
  /// Authenticates a user with [username] and [password].
  ///
  /// Returns a [UserModel] if successful, throws an exception otherwise.
  Future<UserModel> login({
    required String username,
    required String password,
    required String fcmToken,
    required String refreshToken,
    required DeviceModel deviceInfo,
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
    required String fcmToken,
    required String refreshToken,
    required DeviceModel deviceInfo,
  }) async {
    final response = await _apiService.call(
      'user/api/v1/authenticate',
      method: MethodRequest.POST,
      logRequestUrl: false,
      logRequestHeader: false,
      logRequestBody: false,
      logResponseBody: true,
      request: {
        "username": username,
        "password": password,
        'fcmToken': fcmToken,
        'refreshToken': refreshToken,
        'deviceInfo': deviceInfo.toJson(),
      },
    );

    final body = response.data as Map<String, dynamic>;

    // Server may return HTTP 200 but with a failure flag in the body.
    // Extract the error message from the response so the user sees
    // a meaningful message instead of a generic error.
    final isSuccess = body['success'] as bool? ?? body['status'] as bool? ?? true;
    if (!isSuccess) {
      throw ServerResponseException(
        message: body['message'] as String? ?? 'Login gagal. Silakan coba lagi.',
        statusCode: response.statusCode,
        data: body,
      );
    }

    return UserModel.fromJson(body['data'] as Map<String, dynamic>);
  }
}
