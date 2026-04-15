import 'package:equatable/equatable.dart';

/// [UserEntity] represents the pure core business model for an authenticated user.
///
/// This class is part of the Domain layer and is independent of any external
/// frameworks or data formats (JSON, DB, etc).
class UserEntity extends Equatable {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String gender;
  final String image;
  final String accessToken;
  final String refreshToken;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.image,
    required this.accessToken,
    required this.refreshToken,
  });

  /// Helper to get the full name of the user.
  String get fullName => '$firstName $lastName';

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        firstName,
        lastName,
        gender,
        image,
        accessToken,
        refreshToken,
      ];
}
