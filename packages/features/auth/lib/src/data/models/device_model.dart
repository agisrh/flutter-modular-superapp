import 'package:auth/src/domain/entities/device_entity.dart';

/// [DeviceModel] is the data transfer object that handles JSON serialization.
///
/// It extends [DeviceEntity] to satisfy domain requirements while providing
/// mapping logic from/to the API format.
class DeviceModel extends DeviceEntity {
  const DeviceModel({
    required super.systemVersion,
    required super.sdk,
    required super.manufacturer,
    required super.brand,
    required super.model,
    required super.appVersion,
    required super.loginDate,
    required super.userid,
  });

  /// Creates a [DeviceModel] from a JSON map.
  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      systemVersion: json['systemVersion'] as String,
      sdk: json['sdk'] as String,
      manufacturer: json['manufacturer'] as String,
      brand: json['brand'] as String,
      model: json['model'] as String,
      appVersion: json['appVersion'] as String,
      loginDate: json['loginDate'] as String,
      userid: json['userid'] as String,
    );
  }

  /// Converts a [DeviceModel] instance to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'systemVersion': systemVersion,
      'sdk': sdk,
      'manufacturer': manufacturer,
      'brand': brand,
      'model': model,
      'appVersion': appVersion,
      'loginDate': loginDate,
      'userid': userid,
    };
  }
}
