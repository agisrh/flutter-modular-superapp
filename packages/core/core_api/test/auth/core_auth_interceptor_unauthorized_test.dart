import 'dart:async';
import 'dart:convert';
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

void main() {
  group('CoreAuthInterceptor', () {
    late FakeAppStorage storage;
    setUp(() {
      storage = FakeAppStorage();
    });
    test(
      'applies custom HeaderScheme on initial request and retry after refresh',
      () async {
        storage.accessToken = 'old-token';
        storage.refreshToken = 'valid-refresh-token';

        final customAuth = ApiAuth(
          scheme: const HeaderScheme('X-Auth-Token'),
          tokens: SessionTokenSource(storage),
          refresh: TokenRefreshConfig(endpoint: 'api/v1/auth/refresh'),
        );

        final refreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.example.com/'),
        );
        String? retryAuthHeader;
        bool? retryHasAuthorizationHeader;
        refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          if (options.path.contains('refresh')) {
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'code': 'OK',
                'data': {
                  'accessToken': 'new-token-999',
                  'refreshToken': 'new-refresh-999',
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          } else {
            retryAuthHeader = options.headers['X-Auth-Token'] as String?;
            retryHasAuthorizationHeader = options.headers.containsKey(
              'Authorization',
            );
            return ResponseBody.fromString(
              jsonEncode({'success': true, 'data': 'ok'}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
        });

        final interceptor = CoreAuthInterceptor(
          storage,
          auth: customAuth,
          refreshDio: refreshDio,
        );

        String? initialAuthHeader;
        bool? initialHasAuthorizationHeader;
        var callCount = 0;
        final mainDio = Dio(BaseOptions(baseUrl: 'https://api.example.com/'));
        mainDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          callCount++;
          initialAuthHeader = options.headers['X-Auth-Token'] as String?;
          initialHasAuthorizationHeader = options.headers.containsKey(
            'Authorization',
          );
          return ResponseBody.fromString(
            jsonEncode({'message': 'Unauthorized'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });
        mainDio.interceptors.add(interceptor);

        final response = await mainDio.get<Map<String, dynamic>>(
          'api/v1/items',
        );

        expect(callCount, 1);
        expect(initialAuthHeader, 'old-token');
        expect(initialHasAuthorizationHeader, isFalse);

        expect(retryAuthHeader, 'new-token-999');
        expect(retryHasAuthorizationHeader, isFalse);
        expect(storage.accessToken, 'new-token-999');
        expect(storage.refreshToken, 'new-refresh-999');
        expect(response.statusCode, 200);
      },
    );
    test(
      'custom isUnauthorized predicate (e.g. 403) triggers token refresh',
      () async {
        storage.accessToken = 'token-403';
        storage.refreshToken = 'refresh-403';

        final customAuth = ApiAuth(
          tokens: SessionTokenSource(storage),
          isUnauthorized: (err) => err.response?.statusCode == 403,
          refresh: TokenRefreshConfig(endpoint: 'api/v1/auth/refresh'),
        );

        final refreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.example.com/'),
        );
        var refreshed = false;
        refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          if (options.path.contains('refresh')) {
            refreshed = true;
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'code': 'OK',
                'data': {'accessToken': 'token-recovered'},
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          } else {
            return ResponseBody.fromString(
              jsonEncode({'success': true, 'data': 'recovered'}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
        });

        final interceptor = CoreAuthInterceptor(
          storage,
          auth: customAuth,
          refreshDio: refreshDio,
        );

        final mainDio = Dio(BaseOptions(baseUrl: 'https://api.example.com/'));
        mainDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode({'message': 'Forbidden'}),
            403,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });
        mainDio.interceptors.add(interceptor);

        final response = await mainDio.get<Map<String, dynamic>>(
          'api/v1/protected',
        );
        expect(refreshed, isTrue);
        expect(storage.accessToken, 'token-recovered');
        expect(response.statusCode, 200);
      },
    );
    test(
      'invalid refresh response (401) clears session and emits SessionExpired',
      () async {
        storage.accessToken = 'stale-token';
        storage.refreshToken = 'bad-refresh';

        final refreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.example.com/'),
        );
        refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode({'message': 'Invalid refresh token'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        final interceptor = CoreAuthInterceptor(
          storage,
          refreshDio: refreshDio,
        );

        final mainDio = Dio(BaseOptions(baseUrl: 'https://api.example.com/'));
        mainDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode({'message': 'Unauthorized'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });
        mainDio.interceptors.add(interceptor);

        SessionEvent? receivedEvent;
        final sub = SessionEventBus.instance.stream.listen((event) {
          receivedEvent = event;
        });

        await expectLater(
          () => mainDio.get<void>('api/v1/items'),
          throwsA(
            isA<DioException>().having(
              (e) => e.response?.statusCode,
              'status',
              401,
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);
        expect(storage.loggedOut, isTrue);
        expect(storage.accessToken, isEmpty);
        expect(receivedEvent, isA<SessionExpired>());

        await sub.cancel();
      },
    );
  });
}
