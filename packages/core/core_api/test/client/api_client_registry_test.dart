import 'dart:typed_data';

import 'package:core_api/core_api.dart';
import 'package:core_api/src/interceptors/auth_interceptor.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

typedef RequestHandler = Future<ResponseBody> Function(RequestOptions options);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final RequestHandler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class FakeAppStorage implements AppStorage {
  @override
  String accessToken = '';

  @override
  String refreshToken = '';

  @override
  String language = 'id';

  @override
  String fcmToken = '';

  @override
  String themeMode = 'system';

  @override
  bool hasSeenOnboarding = true;

  bool loggedOut = false;

  @override
  Future<void> init() async {}

  @override
  Future<void> logout() async {
    loggedOut = true;
    accessToken = '';
    refreshToken = '';
  }
}

class TrackingInterceptor extends Interceptor {
  int requestCount = 0;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requestCount++;
    super.onRequest(options, handler);
  }
}

void main() {
  group('CoreApiService per-service client', () {
    late FakeAppStorage storage;
    setUp(() {
      storage = FakeAppStorage();
      ApiClientRegistry.instance.reset();
    });
    tearDown(() {
      ApiClientRegistry.instance.reset();
    });
    test(
      'ApiClientRegistry.addInterceptor installs interceptor on all clients',
      () async {
        final primaryInterceptor = CoreAuthInterceptor(storage);
        final primaryClient = CoreApiService.primary(primaryInterceptor);

        final serviceA = CoreApiService.forService(
          baseUrl: 'https://service-a.local/',
          auth: null,
          storage: storage,
        );
        final serviceB = CoreApiService.forService(
          baseUrl: 'https://service-b.local/',
          auth: null,
          storage: storage,
        );

        ApiClientRegistry.instance.registerPrimary(primaryClient);
        ApiClientRegistry.instance.registerService('service_a', serviceA);
        ApiClientRegistry.instance.registerService('service_b', serviceB);

        expect(ApiClientRegistry.instance.byName('service_a'), same(serviceA));
        expect(ApiClientRegistry.instance.byName('SERVICE_B'), same(serviceB));
        expect(ApiClientRegistry.instance.byName('unknown'), isNull);

        final tracker = TrackingInterceptor();
        ApiClientRegistry.instance.addInterceptor(tracker);

        // Verify that tracker interceptor is present in primary and all registered services.
        expect(primaryClient.dio.interceptors.contains(tracker), isTrue);
        expect(serviceA.dio.interceptors.contains(tracker), isTrue);
        expect(serviceB.dio.interceptors.contains(tracker), isTrue);

        // Verify that late-registered service also receives previously added interceptors.
        final serviceC = CoreApiService.forService(
          baseUrl: 'https://service-c.local/',
          auth: null,
          storage: storage,
        );
        ApiClientRegistry.instance.registerService('service_c', serviceC);
        expect(serviceC.dio.interceptors.contains(tracker), isTrue);
      },
    );
  });
}
