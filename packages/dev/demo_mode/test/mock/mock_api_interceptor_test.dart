import 'dart:convert';
import 'dart:typed_data';

import 'package:demo_mode/demo_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingAdapter implements HttpClientAdapter {
  int callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    return ResponseBody.fromString(
      jsonEncode({'source': 'network'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('MockApiRegistry', () {
    test('normalizes paths and matches HTTP methods case-insensitively', () {
      final registry = MockApiRegistry();
      registry.register('post', '/auth/login/', (_) => MockApiResponse.ok({}));

      expect(registry.contains('POST', 'auth/login'), isTrue);
      expect(
        registry.contains('post', 'https://api.example.com/auth/login?foo=1'),
        isTrue,
      );
      expect(registry.match('GET', 'auth/login'), isNull);

      registry.unregister('POST', 'auth/login');
      expect(registry.contains('POST', 'auth/login'), isFalse);
    });

    test('registerAll and clear manage batch routes cleanly', () {
      final registry = MockApiRegistry([
        MockApiRoute(
          method: 'GET',
          path: 'api/v1/modules',
          handler: (_) => MockApiResponse.ok(const {'modules': []}),
        ),
        MockApiRoute(
          method: 'POST',
          path: 'user/api/v1/refresh-token',
          handler: (_) => MockApiResponse.ok(const {'token': 'next'}),
        ),
      ]);

      expect(registry.contains('GET', 'api/v1/modules'), isTrue);
      expect(registry.contains('POST', 'user/api/v1/refresh-token'), isTrue);

      registry.clear();
      expect(registry.contains('GET', 'api/v1/modules'), isFalse);
    });
  });

  group('MockApiInterceptor', () {
    late MockApiRegistry registry;
    late _RecordingAdapter adapter;
    late Dio dio;

    setUp(() {
      registry = MockApiRegistry();
      adapter = _RecordingAdapter();
      dio = Dio(BaseOptions(baseUrl: 'https://api.internal.local/'));
      dio.httpClientAdapter = adapter;
    });

    test('resolves 200 JSON without touching network adapter when enabled',
        () async {
      MockApiRequest? captured;
      registry.register('POST', 'auth/login', (request) {
        captured = request;
        return MockApiResponse.ok({'accessToken': 'demo-jwt'});
      });

      dio.interceptors.add(
        MockApiInterceptor(
          registry,
          isEnabled: true,
          defaultDelay: Duration.zero,
        ),
      );

      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        queryParameters: {'source': 'mobile'},
        options: Options(headers: {'X-Trace': '123'}),
        data: {'username': 'demo'},
      );

      expect(adapter.callCount, 0);
      expect(response.statusCode, 200);
      expect(response.data, {'accessToken': 'demo-jwt'});
      expect(
        response.headers.value(Headers.contentTypeHeader),
        Headers.jsonContentType,
      );
      expect(captured?.method, 'POST');
      expect(captured?.path, 'auth/login');
      expect(captured?.queryParameters, {'source': 'mobile'});
      expect(captured?.headers['X-Trace'], '123');
      expect(captured?.data, {'username': 'demo'});
    });

    test('rejects with DioException badResponse for simulated 4xx/5xx errors',
        () async {
      registry.register('GET', 'api/v1/modules', (_) {
        return MockApiResponse.error(
          statusCode: 500,
          data: {'message': 'Internal server error'},
        );
      });

      dio.interceptors.add(
        MockApiInterceptor(
          registry,
          isEnabled: true,
          defaultDelay: Duration.zero,
        ),
      );

      await expectLater(
        () => dio.get<void>('api/v1/modules'),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.response?.statusCode, 'statusCode', 500)
              .having(
                (e) => e.response?.data,
                'data',
                {'message': 'Internal server error'},
              ),
        ),
      );
      expect(adapter.callCount, 0);
    });

    test('passes through to network when handler returns null or route missing',
        () async {
      registry.register('GET', 'api/v1/live-or-passthrough', (_) => null);
      dio.interceptors.add(
        MockApiInterceptor(
          registry,
          isEnabled: true,
          defaultDelay: Duration.zero,
        ),
      );

      final res1 =
          await dio.get<Map<String, dynamic>>('api/v1/live-or-passthrough');
      final res2 = await dio.get<Map<String, dynamic>>('api/v1/unregistered');

      expect(res1.data, {'source': 'network'});
      expect(res2.data, {'source': 'network'});
      expect(adapter.callCount, 2);
    });

    test('skips mock interception completely when disabled', () async {
      registry.register(
        'GET',
        'api/v1/modules',
        (_) => MockApiResponse.ok({'source': 'mock'}),
      );
      dio.interceptors.add(
        MockApiInterceptor(
          registry,
          isEnabled: false,
          defaultDelay: Duration.zero,
        ),
      );

      final response = await dio.get<Map<String, dynamic>>('api/v1/modules');

      expect(response.data, {'source': 'network'});
      expect(adapter.callCount, 1);
    });

    test('rejects cleanly when mock handler throws an exception', () async {
      registry.register('POST', 'auth/login', (_) {
        throw StateError('Malformed mock fixture');
      });
      dio.interceptors.add(
        MockApiInterceptor(
          registry,
          isEnabled: true,
          defaultDelay: Duration.zero,
        ),
      );

      await expectLater(
        () => dio.post<void>('auth/login'),
        throwsA(
          isA<DioException>()
              .having((e) => e.error, 'error', isA<StateError>()),
        ),
      );
      expect(adapter.callCount, 0);
    });
  });
}

