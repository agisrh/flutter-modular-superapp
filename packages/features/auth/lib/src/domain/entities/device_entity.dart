import 'package:equatable/equatable.dart';

/// [DeviceEntity] represents the pure core business model for a device.
///
/// This class is part of the Domain layer and is independent of any external
/// frameworks or data formats (JSON, DB, etc).
class DeviceEntity extends Equatable {
  final String systemVersion;
  final String sdk;
  final String manufacturer;
  final String brand;
  final String model;
  final String appVersion;
  final String loginDate;
  final String userid;

  const DeviceEntity({
    required this.systemVersion,
    required this.sdk,
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.appVersion,
    required this.loginDate,
    required this.userid,
  });

  @override
  List<Object?> get props => [
        systemVersion,
        sdk,
        manufacturer,
        brand,
        model,
        appVersion,
        loginDate,
        userid,
      ];
}
