import 'package:core_api/core_api.dart';
import 'package:auth/src/data/models/device_model.dart';
import 'package:auth/src/domain/entities/user_entity.dart';

/// [AuthRepository] defines the domain contract for authentication.
///
/// It returns [Either] a [Failure] or a [UserEntity].
abstract class AuthRepository {
  /// Authenticats a user and returns their profile.
  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
    required String fcmToken,
    required String refreshToken,
    required DeviceModel deviceInfo,
  });

  /// Clears the user session and logs out.
  Future<void> logout();
}
