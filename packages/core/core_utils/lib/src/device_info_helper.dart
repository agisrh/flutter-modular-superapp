import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DeviceGeneralInfo {
  final String systemVersion;
  final String sdk;
  final String manufacturer;
  final String brand;
  final String model;
  final String appVersion;

  const DeviceGeneralInfo({
    required this.systemVersion,
    required this.sdk,
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.appVersion,
  });
}

class DeviceInfoHelper {
  DeviceInfoHelper._();

  static Future<DeviceGeneralInfo> getDeviceInfo() async {
    String systemVersion = "";
    String sdk = "";
    String manufacturer = "";
    String brand = "";
    String model = "";
    String appVersion = "";

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = packageInfo.version;

      final deviceInfoPlugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        systemVersion = androidInfo.version.release;
        sdk = androidInfo.version.sdkInt.toString();
        manufacturer = androidInfo.manufacturer;
        brand = androidInfo.brand;
        model = androidInfo.model;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        systemVersion = iosInfo.systemVersion;
        sdk = iosInfo.systemName;
        manufacturer = "Apple";
        brand = "Apple";
        model = iosInfo.model;
      } else {
        systemVersion = Platform.operatingSystemVersion;
        sdk = "unknown";
        manufacturer = "unknown";
        brand = "unknown";
        model = Platform.operatingSystem;
      }
    } catch (_) {
      systemVersion = "unknown";
      sdk = "unknown";
      manufacturer = "unknown";
      brand = "unknown";
      model = "unknown";
      appVersion = "1.0.0";
    }

    return DeviceGeneralInfo(
      systemVersion: systemVersion,
      sdk: sdk,
      manufacturer: manufacturer,
      brand: brand,
      model: model,
      appVersion: appVersion,
    );
  }
}
