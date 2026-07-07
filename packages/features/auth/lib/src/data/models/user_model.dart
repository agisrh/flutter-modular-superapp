import 'package:auth/src/domain/entities/user_entity.dart';

/// [OrgAccessModel] is the data transfer object for [OrgAccessEntity].
class OrgAccessModel extends OrgAccessEntity {
  const OrgAccessModel({
    required super.orgId,
    required super.orgName,
    required super.orgValue,
    super.orgDescription,
    required super.isReadonly,
    required super.isLoginEnable,
  });

  factory OrgAccessModel.fromJson(Map<String, dynamic> json) {
    return OrgAccessModel(
      orgId: json['org_id'] as int,
      orgName: json['org_name'] as String,
      orgValue: json['org_value'] as String,
      orgDescription: json['org_description'] as String?,
      isReadonly: json['is_readonly'] as bool? ?? false,
      isLoginEnable: json['is_login_enable'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'org_id': orgId,
      'org_name': orgName,
      'org_value': orgValue,
      'org_description': orgDescription,
      'is_readonly': isReadonly,
      'is_login_enable': isLoginEnable,
    };
  }
}

/// [UserModel] is the data transfer object that handles JSON serialization.
///
/// It extends [UserEntity] to satisfy domain requirements while providing
/// mapping logic from/to the API format.
class UserModel extends UserEntity {
  const UserModel({
    required super.accessToken,
    required super.refreshToken,
    required super.tokenType,
    required super.tokenExpDate,
    required super.userid,
    required super.username,
    required super.email,
    required super.name,
    required super.posisi,
    required super.lokasiKerja,
    required super.jabatan,
    required super.roles,
    required super.authorities,
    required super.orgAccess,
  });

  /// Creates a [UserModel] from a JSON map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      accessToken: json['token'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      tokenType: json['type'] as String? ?? 'Bearer',
      tokenExpDate: json['tokenExpDate'] as int? ?? 0,
      userid: json['userid'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      posisi: json['posisi'] as String? ?? '',
      lokasiKerja: json['lokasi_kerja'] as String? ?? '',
      jabatan: json['jabatan'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      authorities: (json['authorities'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      orgAccess: (json['org_access'] as List<dynamic>?)
              ?.map((e) => OrgAccessModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Converts a [UserModel] instance to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'token': accessToken,
      'refreshToken': refreshToken,
      'type': tokenType,
      'tokenExpDate': tokenExpDate,
      'userid': userid,
      'username': username,
      'email': email,
      'name': name,
      'posisi': posisi,
      'lokasi_kerja': lokasiKerja,
      'jabatan': jabatan,
      'roles': roles,
      'authorities': authorities,
      'org_access': (orgAccess as List<OrgAccessModel>)
          .map((e) => e.toJson())
          .toList(),
    };
  }
}
