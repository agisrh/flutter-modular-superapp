import 'package:injectable/injectable.dart';
import 'package:core_storage/src/local_storage_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A [LocalStorageProvider] implementation that uses [FlutterSecureStorage].
///
/// This provider is intended for sensitive data like authentication tokens.
@Named('secure')
@LazySingleton(as: LocalStorageProvider)
class SecureStorageProvider implements LocalStorageProvider {
  final FlutterSecureStorage _storage;

  SecureStorageProvider() : _storage = const FlutterSecureStorage();

  @override
  Future<void> init() async {
    // FlutterSecureStorage does not require explicit initialization.
  }

  @override
  dynamic get(String key) => _storage.read(key: key);

  /// Specialized getter for secure storage since it's inherently asynchronous.
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> put(String key, dynamic value) async {
    await _storage.write(key: key, value: value.toString());
  }

  @override
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  @override
  Future<void> clear() async {
    await _storage.deleteAll();
  }
}
