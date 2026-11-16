import 'package:equatable/equatable.dart';

/// [UserEntity] represents the pure core business model for an authenticated user.
///
/// This class is part of the Domain layer and is independent of any external
/// frameworks or data formats (JSON, DB, etc).
class UserEntity extends Equatable {
  final String accessToken;
  final String refreshToken;

  const UserEntity({
    required this.accessToken,
    required this.refreshToken,
  });

  @override
  List<Object?> get props => [
        accessToken,
        refreshToken,
      ];
}
