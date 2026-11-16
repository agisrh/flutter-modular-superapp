import 'dart:developer' as dev;
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// A Hive-based implementation of [LocalStorageProvider].
///
/// This provider handles the low-level Hive initialization and box operations.
/// It dynamically selects the box name based on the current environment flavor
/// defined in [AppEnv].
@LazySingleton(as: LocalStorageProvider)
class HiveStorageProvider implements LocalStorageProvider {
  Box? _box;

  /// The name of the box, retrieved from environment configuration.
  final String _boxName = AppEnv.storage.localBox;

  @override
  Future<void> init() async {
    if (_box != null) return;

    try {
      await Hive.initFlutter();
      _box = await Hive.openBox(_boxName);
      dev.log("Hive Box '$_boxName' initialized", name: "HiveStorageProvider");
    } catch (e) {
      dev.log("Failed to initialize Hive: $e",
          name: "HiveStorageProvider", error: e);
      rethrow;
    }
  }

  @override
  dynamic get(String key) {
    if (_box == null) {
      dev.log(
          "Warning: Box not initialized. Attempting to get key '$key' before init.",
          name: "HiveStorageProvider");
      return null;
    }
    return _box!.get(key);
  }

  @override
  Future<void> put(String key, value) async {
    if (_box == null) await init();
    await _box!.put(key, value);
  }

  @override
  Future<void> delete(String key) async {
    if (_box == null) await init();
    await _box!.delete(key);
  }

  @override
  Future<void> clear() async {
    if (_box == null) return;
    await _box!.clear();
  }
}
