import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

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
    test('concurrent 401 responses only trigger refresh once', () async {
      storage.accessToken = 'old-token';
      storage.refreshToken = 'refresh-123';

      var refreshEndpointCalls = 0;
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://api.example.com/'));
      refreshDio.httpClientAdapter = FakeHttpClientAdapter((options) async {
        if (options.path.contains('refresh')) {
          refreshEndpointCalls++;
          // Simulate slight network latency
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return ResponseBody.fromString(
            jsonEncode({
              'success': true,
              'code': 'OK',
              'data': {
                'accessToken': 'shared-new-token',
                'refreshToken': 'shared-new-refresh',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        } else {
          return ResponseBody.fromString(
            jsonEncode({'data': 'success-${options.path}'}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
      });

      final interceptor = CoreAuthInterceptor(storage, refreshDio: refreshDio);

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

      final future1 = mainDio.get<Map<String, dynamic>>('api/v1/item1');
      final future2 = mainDio.get<Map<String, dynamic>>('api/v1/item2');
      final future3 = mainDio.get<Map<String, dynamic>>('api/v1/item3');

      final results = await Future.wait([future1, future2, future3]);

      expect(refreshEndpointCalls, 1);
      expect(results[0].statusCode, 200);
      expect(results[1].statusCode, 200);
      expect(results[2].statusCode, 200);
      expect(storage.accessToken, 'shared-new-token');
      expect(storage.refreshToken, 'shared-new-refresh');
    });
  });
}
