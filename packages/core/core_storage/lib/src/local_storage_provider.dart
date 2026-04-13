/// A generic interface for local data persistence.
/// 
/// This abstraction allows the application to swap storage engines 
/// (e.g., Hive, SQLite, SharedPreferences) without affecting business logic.
abstract class LocalStorageProvider {
  /// Initializes the storage engine.
  Future<void> init();
  
  /// Persists a [value] associated with a [key].
  Future<void> put(String key, dynamic value);
  
  /// Retrieves a value for a given [key]. 
  /// Returns `null` if the key does not exist.
  dynamic get(String key);
  
  /// Removes the value associated with [key].
  Future<void> delete(String key);
  
  /// Wipes all data from this storage provider.
  Future<void> clear();
}
