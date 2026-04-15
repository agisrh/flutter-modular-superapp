import 'package:core_api/core_api.dart';
import 'package:auth/src/domain/entities/user_entity.dart';

/// [AuthRepository] defines the domain contract for authentication.
///
/// It returns [Either] a [Failure] or a [UserEntity].
abstract class AuthRepository {
  /// Authenticats a user and returns their profile.
  Future<Either<Failure, UserEntity>> login({
    required String username,
    required String password,
    int? expiresInMins = 60,
  });

  /// Clears the user session and logs out.
  Future<void> logout();
}
