import 'package:core_api/src/auth/api_auth.dart';
import 'package:core_api/src/interceptors/auth_interceptor.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:tecta_inspector/tecta_inspector.dart';

@lazySingleton
class CoreApiService {
  late final TcHttp _service;
  final CoreAuthInterceptor? _authInterceptor;
  final String _baseUrl;

  /// Creates the primary client (the global base URL and the session auth interceptor).
  @factoryMethod
  factory CoreApiService.primary(CoreAuthInterceptor authInterceptor) {
    return CoreApiService._(
      baseUrl: AppEnv.api.baseUrl(),
      authInterceptor: authInterceptor,
    );
  }

  /// Creates a [CoreApiService] configured for a specific declared service.
  ///
  /// If [auth] is `null`, no authentication credentials are attached and
  /// unauthorized responses are not refreshed.
  factory CoreApiService.forService({
    required String baseUrl,
    ApiAuth? auth,
    AppStorage? storage,
    String? refreshBaseUrl,
    CoreAuthInterceptor? authInterceptor,
  }) {
    final interceptor = authInterceptor ??
        (auth != null && storage != null
            ? CoreAuthInterceptor(
                storage,
                auth: auth,
                refreshBaseUrl: refreshBaseUrl,
              )
            : (storage != null ? CoreAuthInterceptor.none(storage) : null));
    return CoreApiService._(baseUrl: baseUrl, authInterceptor: interceptor);
  }

  CoreApiService._({
    required String baseUrl,
    required CoreAuthInterceptor? authInterceptor,
  })  : _baseUrl = baseUrl,
        _authInterceptor = authInterceptor {
    _service = TcHttp(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      checkConnectivity: !AppEnv.features.isDemoMode,
      interceptors: [
        if (authInterceptor != null) authInterceptor,
      ],
    );
  }

  /// The configured base URL of this API client.
  String get baseUrl => _baseUrl;

  /// The underlying Dio instance.
  Dio get dio => _service.dio;

  /// The auth interceptor attached to this client, or `null` if none.
  CoreAuthInterceptor? get authInterceptor => _authInterceptor;

  /// Registers an additional Dio [Interceptor] on the HTTP client and, by
  /// default, also on the refresh-token client used after `401` responses.
  void addInterceptor(
    Interceptor interceptor, {
    bool includeRefreshClient = true,
  }) {
    if (!_service.dio.interceptors.contains(interceptor)) {
      _service.dio.interceptors.add(interceptor);
    }
    if (includeRefreshClient) {
      _authInterceptor?.addRefreshInterceptor(interceptor);
    }
  }

  /// Perform a network request using the underlying TcHttp service.
  Future<Response> call(
    String url, {
    MethodRequest method = MethodRequest.POST,
    Map<String, dynamic>? queryParameters,
    dynamic request,
    Options? options,
    bool logRequestUrl = false,
    bool logRequestHeader = false,
    bool logRequestBody = false,
    bool logResponseBody = true,
    bool logResponseHeader = false,
    bool logResponseError = true,
  }) {
    return _service.call(
      url,
      method: method,
      queryParameters: queryParameters,
      request: request,
      options: options,
      logRequestUrl: logRequestUrl,
      logRequestHeader: logRequestHeader,
      logRequestBody: logRequestBody,
      logResponseBody: logResponseBody,
      logResponseHeader: logResponseHeader,
      logResponseError: logResponseError,
    );
  }
}
