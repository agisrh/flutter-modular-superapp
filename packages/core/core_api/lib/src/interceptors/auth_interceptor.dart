import 'package:dio_api_services/dio_api_services.dart';
import 'package:core_storage/core_storage.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class CoreAuthInterceptor extends Interceptor {
  final AppStorage _storage;

  CoreAuthInterceptor(this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.authToken;
    final language = _storage.language;

    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    options.headers['Accept-Language'] = language;
    
    super.onRequest(options, handler);
  }
}
