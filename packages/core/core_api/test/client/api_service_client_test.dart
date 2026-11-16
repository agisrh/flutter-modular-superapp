import 'dart:convert';
import 'dart:typed_data';

import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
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
    test('service client uses its own base URL', () async {
      final serviceClient = CoreApiService.forService(
        baseUrl: 'https://reports.example.test/',
        auth: null,
        storage: storage,
      );

      String? capturedBaseUrl;
      serviceClient.dio.httpClientAdapter = FakeHttpClientAdapter((
        options,
      ) async {
        capturedBaseUrl = options.baseUrl;
        return ResponseBody.fromString(
          jsonEncode({'success': true, 'data': 'ok'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await serviceClient.call('api/v1/reports/status');

      expect(response.statusCode, 200);
      expect(capturedBaseUrl, 'https://reports.example.test/');
      expect(serviceClient.baseUrl, 'https://reports.example.test/');
    });
    test(
      'session auth applies custom header and refresh targets auth host',
      () async {
        storage.accessToken = 'reports-old-token';
        storage.refreshToken = 'auth-refresh-token';

        final authSpec = const ApiAuthSpec.session(
          headerName: 'X-Reports-Token',
          prefix: 'Bearer',
        );
        final apiAuth = apiAuthFromSpec(authSpec, storage);

        final serviceClient = CoreApiService.forService(
          baseUrl: 'https://reports.example.test/',
          auth: apiAuth,
          storage: storage,
          refreshBaseUrl: 'https://auth-api.example.test/',
        );

        String? capturedInitialHeader;
        String? capturedRetryHeader;
        String? refreshHostCalled;

        // Mock the refresh client on the auth interceptor.
        serviceClient.authInterceptor?.refreshDio.httpClientAdapter =
            FakeHttpClientAdapter((options) async {
          if (options.path.contains('refresh')) {
            refreshHostCalled = options.baseUrl;
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'data': {
                  'accessToken': 'reports-new-token',
                  'refreshToken': 'auth-new-refresh',
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          } else {
            // Retry request executed through _refreshDio.fetch(retryOptions)
            capturedRetryHeader = options.headers['X-Reports-Token'] as String?;
            return ResponseBody.fromString(
              jsonEncode({'success': true, 'data': 'reports-data'}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
        });

        // Mock service client adapter: 401 on initial call.
        var callCount = 0;
        serviceClient.dio.httpClientAdapter = FakeHttpClientAdapter((
          options,
        ) async {
          callCount++;
          capturedInitialHeader = options.headers['X-Reports-Token'] as String?;
          return ResponseBody.fromString(
            jsonEncode({'message': 'Unauthorized'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        final response = await serviceClient.call('api/v1/vehicles');

        expect(response.statusCode, 200);
        expect(callCount, 1);
        expect(capturedInitialHeader, 'Bearer reports-old-token');
        expect(refreshHostCalled, 'https://auth-api.example.test/');
        expect(capturedRetryHeader, 'Bearer reports-new-token');
        expect(storage.accessToken, 'reports-new-token');
        expect(storage.refreshToken, 'auth-new-refresh');
      },
    );
    test(
        'staticToken applies static token, never calls refresh and never modifies storage',
        () async {
      storage.accessToken = 'session-token-should-not-change';
      storage.refreshToken = 'session-refresh-should-not-change';

      final authSpec = const ApiAuthSpec.staticToken(
        token: 'fixed-secret-key-123',
        headerName: 'X-Api-Key',
      );
      final apiAuth = apiAuthFromSpec(authSpec, storage);

      final serviceClient = CoreApiService.forService(
        baseUrl: 'https://external.example.test/',
        auth: apiAuth,
        storage: storage,
      );

      String? capturedHeader;
      var callCount = 0;
      serviceClient.dio.httpClientAdapter = FakeHttpClientAdapter((
        options,
      ) async {
        callCount++;
        capturedHeader = options.headers['X-Api-Key'] as String?;
        return ResponseBody.fromString(
          jsonEncode({'message': 'Unauthorized'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      await expectLater(
        () => serviceClient.call('api/v1/external-data'),
        throwsA(
          isA<ServerResponseException>().having(
            (e) => e.statusCode,
            'statusCode',
            401,
          ),
        ),
      );

      expect(callCount, 1);
      expect(capturedHeader, 'fixed-secret-key-123');
      // Storage must not be modified or logged out on static token failure.
      expect(storage.loggedOut, isFalse);
      expect(storage.accessToken, 'session-token-should-not-change');
      expect(storage.refreshToken, 'session-refresh-should-not-change');
    });
    test('none auth attaches no auth headers and never sends tokens', () async {
      storage.accessToken = 'user-session-token';
      storage.refreshToken = 'user-refresh-token';

      const authSpec = ApiAuthSpec.none();
      final apiAuth = apiAuthFromSpec(authSpec, storage);
      expect(apiAuth, isNull);

      final serviceClient = CoreApiService.forService(
        baseUrl: 'https://public.example.test/',
        auth: apiAuth,
        storage: storage,
      );

      Map<String, dynamic>? capturedHeaders;
      serviceClient.dio.httpClientAdapter = FakeHttpClientAdapter((
        options,
      ) async {
        capturedHeaders = Map<String, dynamic>.from(options.headers);
        return ResponseBody.fromString(
          jsonEncode({'success': true, 'data': 'public-info'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await serviceClient.call('api/v1/public-info');

      expect(response.statusCode, 200);
      expect(capturedHeaders?.containsKey('Authorization'), isFalse);
      expect(capturedHeaders?.containsKey('X-Auth-Token'), isFalse);
      expect(capturedHeaders?.containsKey('X-Api-Key'), isFalse);
    });
  });
}
