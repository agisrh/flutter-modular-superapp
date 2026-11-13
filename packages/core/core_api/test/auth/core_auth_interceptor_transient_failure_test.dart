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
      'empty accessToken from refresh is treated as invalid token (logs out)',
      () async {
        storage.accessToken = 'stale-token';
        storage.refreshToken = 'refresh-with-empty-access';

        final refreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.example.com/'),
        );
        refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode({
              'success': true,
              'data': {'accessToken': ''},
            }),
            200,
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
          throwsA(isA<DioException>()),
        );

        await Future<void>.delayed(Duration.zero);
        expect(storage.loggedOut, isTrue);
        expect(receivedEvent, isA<SessionExpired>());

        await sub.cancel();
      },
    );
    test(
      'transient failure on refresh (500) does NOT clear session or logout',
      () async {
        storage.accessToken = 'valid-token';
        storage.refreshToken = 'valid-refresh';

        final refreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.example.com/'),
        );
        refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          return ResponseBody.fromString('Internal Server Error', 500);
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
        expect(storage.loggedOut, isFalse);
        expect(storage.accessToken, 'valid-token');
        expect(storage.refreshToken, 'valid-refresh');
        expect(receivedEvent, isNull);

        await sub.cancel();
      },
    );
    test(
      'transient network timeout on refresh does NOT clear session or logout',
      () async {
        storage.accessToken = 'valid-token';
        storage.refreshToken = 'valid-refresh';

        final refreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.example.com/'),
        );
        refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
            error: 'Connection timed out',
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
        expect(storage.loggedOut, isFalse);
        expect(storage.accessToken, 'valid-token');
        expect(storage.refreshToken, 'valid-refresh');
        expect(receivedEvent, isNull);

        await sub.cancel();
      },
    );
  });
}
