import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:core_api/core_api.dart';

/// [UserModel] is the data transfer object that handles JSON serialization.
///
/// It extends [UserEntity] to satisfy domain requirements while providing
/// mapping logic from/to the API format.
class UserModel extends UserEntity {
  const UserModel({
    required super.accessToken,
    required super.refreshToken,
  });

  /// Creates a [UserModel] from an API response map (envelope or direct `data`).
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final payload = ApiResponse.unwrapMap(json);
    return UserModel(
      accessToken: payload['accessToken'] as String? ?? '',
      refreshToken: payload['refreshToken'] as String? ?? '',
    );
  }

  /// Converts a [UserModel] instance to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
