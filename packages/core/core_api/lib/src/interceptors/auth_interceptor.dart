import 'package:injectable/injectable.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio_api_services/dio_api_services.dart';

@lazySingleton
class CoreAuthInterceptor extends Interceptor {
  final AppStorage _storage;

  CoreAuthInterceptor(this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.accessToken;
    final language = _storage.language;

    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    options.headers['Accept-Language'] = language;

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Handle unauthorized (session expired)
      _storage.logout();
      // Optional: Broadcase logout or refresh token logic
    }
    super.onError(err, handler);
  }
}
