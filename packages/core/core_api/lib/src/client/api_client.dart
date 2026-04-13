import 'package:dio_api_services/dio_api_services.dart';
import 'package:core_config/core_config.dart';
import 'package:injectable/injectable.dart';
import '../interceptors/auth_interceptor.dart';

@lazySingleton
class CoreApiService {
  late final DioApiService _service;

  CoreApiService(CoreAuthInterceptor authInterceptor) {
    _service = DioApiService(
      baseUrl: AppEnv.api.baseUrl(),
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      interceptors: [authInterceptor],
    );
  }

  /// Perform a network request using the underlying DioApiService.
  Future<Response> call(
    String url, {
    MethodRequest method = MethodRequest.post,
    Map<String, dynamic>? queryParameters,
    dynamic request,
    Options? options,
  }) {
    return _service.call(
      url,
      method: method,
      queryParameters: queryParameters,
      request: request,
      options: options,
    );
  }
}
