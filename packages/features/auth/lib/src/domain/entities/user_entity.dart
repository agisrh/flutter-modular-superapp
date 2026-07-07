import 'package:equatable/equatable.dart';

/// [OrgAccessEntity] represents a single organization access entry.
class OrgAccessEntity extends Equatable {
  final int orgId;
  final String orgName;
  final String orgValue;
  final String? orgDescription;
  final bool isReadonly;
  final bool isLoginEnable;

  const OrgAccessEntity({
    required this.orgId,
    required this.orgName,
    required this.orgValue,
    this.orgDescription,
    required this.isReadonly,
    required this.isLoginEnable,
  });

  @override
  List<Object?> get props => [orgId, orgName, orgValue, orgDescription, isReadonly, isLoginEnable];
}

/// [UserEntity] represents the pure core business model for an authenticated user.
///
/// This class is part of the Domain layer and is independent of any external
/// frameworks or data formats (JSON, DB, etc).
class UserEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int tokenExpDate;
  final int userid;
  final String username;
  final String email;
  final String name;
  final String posisi;
  final String lokasiKerja;
  final String jabatan;
  final List<String> roles;
  final List<String> authorities;
  final List<OrgAccessEntity> orgAccess;

  const UserEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.tokenExpDate,
    required this.userid,
    required this.username,
    required this.email,
    required this.name,
    required this.posisi,
    required this.lokasiKerja,
    required this.jabatan,
    required this.roles,
    required this.authorities,
    required this.orgAccess,
  });

  @override
  List<Object?> get props => [
        accessToken,
        refreshToken,
        tokenType,
        tokenExpDate,
        userid,
        username,
        email,
        name,
        posisi,
        lokasiKerja,
        jabatan,
        roles,
        authorities,
        orgAccess,
      ];
}
