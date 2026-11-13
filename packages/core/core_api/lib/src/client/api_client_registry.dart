import 'package:dio/dio.dart';
import 'package:meta/meta.dart';

import 'api_client.dart';

/// Central registry holding all initialized API clients (primary client and
/// named per-service clients).
///
/// Allows cross-cutting concerns (e.g. `MockApiInterceptor` in demo mode,
/// logging, metrics) to attach interceptors to all clients uniformly via
/// [addInterceptor].
class ApiClientRegistry {
  ApiClientRegistry._();

  static final ApiClientRegistry instance = ApiClientRegistry._();

  factory ApiClientRegistry() => instance;

  CoreApiService? _primary;
  final Map<String, CoreApiService> _services = {};
  final List<Interceptor> _interceptors = [];

  /// The primary API client used by standard features.
  CoreApiService? get primary => _primary;

  /// Map of registered per-service API clients by service name.
  Map<String, CoreApiService> get services => Map.unmodifiable(_services);

  /// Registers the primary API client.
  void registerPrimary(CoreApiService client) {
    _primary = client;
    for (final interceptor in _interceptors) {
      client.addInterceptor(interceptor);
    }
  }

  /// Registers a named per-service API client.
  void registerService(String name, CoreApiService client) {
    final key = name.trim().toLowerCase();
    _services[key] = client;
    for (final interceptor in _interceptors) {
      client.addInterceptor(interceptor);
    }
  }

  /// Looks up a per-service API client by [name].
  CoreApiService? byName(String name) => _services[name.trim().toLowerCase()];

  /// Attaches [interceptor] to the primary client and all registered service
  /// clients. Also queues [interceptor] so any clients registered in the future
  /// will receive it automatically.
  void addInterceptor(
    Interceptor interceptor, {
    bool includeRefreshClient = true,
  }) {
    if (!_interceptors.contains(interceptor)) {
      _interceptors.add(interceptor);
    }
    _primary?.addInterceptor(
      interceptor,
      includeRefreshClient: includeRefreshClient,
    );
    for (final client in _services.values) {
      client.addInterceptor(
        interceptor,
        includeRefreshClient: includeRefreshClient,
      );
    }
  }

  /// Resets the registry state. Intended strictly for test isolation.
  @visibleForTesting
  void reset() {
    _primary = null;
    _services.clear();
    _interceptors.clear();
  }
}
