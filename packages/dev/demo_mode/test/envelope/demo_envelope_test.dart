import 'package:core_api/core_api.dart';
import 'package:demo_mode/demo_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    DemoEnvelope.reset();
    ApiEnvelopes.reset();
  });

  group('StandardDemoEnvelope', () {
    const envelope = StandardDemoEnvelope();

    test('wrapOk produces snapshot matching standard Spring Boot envelope', () {
      final response = envelope.wrapOk(
        {'token': 'xyz'},
        code: 'OK',
        message: 'Success message',
        meta: {'requestId': 'snap-001'},
      );

      expect(response.statusCode, 200);
      expect(response.statusMessage, 'OK');

      final data = response.data as Map<String, dynamic>;
      expect(data['success'], isTrue);
      expect(data['code'], 'OK');
      expect(data['message'], 'Success message');
      expect(data['data'], {'token': 'xyz'});
      expect(data['meta']['requestId'], 'snap-001');
      expect(data['meta']['timestamp'], isNotNull);
    });

    test(
        'wrapError produces snapshot matching standard Spring Boot error envelope',
        () {
      final response = envelope.wrapError(
        statusCode: 400,
        code: 'VALIDATION_ERROR',
        message: 'Bad fields',
        errors: [
          {'field': 'name', 'code': 'REQUIRED', 'message': 'Name is required'},
        ],
        meta: {'path': '/test'},
      );

      expect(response.statusCode, 400);
      expect(response.statusMessage, 'Bad Request');

      final data = response.data as Map<String, dynamic>;
      expect(data['success'], isFalse);
      expect(data['code'], 'VALIDATION_ERROR');
      expect(data['message'], 'Bad fields');
      expect((data['errors'] as List).length, 1);
      expect(data['meta']['path'], '/test');
      expect(data['meta']['requestId'], 'demo-err-400');
    });
  });

  group('RawDemoEnvelope', () {
    const envelope = RawDemoEnvelope();

    test('wrapOk returns inner data directly without envelope wrappers', () {
      final payload = {'accessToken': 'raw-token', 'expiresIn': 3600};
      final response = envelope.wrapOk(payload);

      expect(response.statusCode, 200);
      expect(response.statusMessage, 'OK');
      expect(response.data, equals(payload));
      expect((response.data as Map).containsKey('success'), isFalse);
      expect((response.data as Map).containsKey('meta'), isFalse);
    });

    test('wrapError returns error fields with HTTP error status', () {
      final response = envelope.wrapError(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: 'Invalid credentials',
      );

      expect(response.statusCode, 401);
      final data = response.data as Map<String, dynamic>;
      expect(data['code'], 'UNAUTHORIZED');
      expect(data['message'], 'Invalid credentials');
      expect(data.containsKey('success'), isFalse);
    });
  });

  group('DemoMockRoutes with RawDemoEnvelope', () {
    late DemoSessionState session;
    late MockApiRegistry registry;
    late Dio dio;

    setUp(() {
      DemoEnvelope.use(const RawDemoEnvelope());
      session = DemoSessionState();
      registry = MockApiRegistry(DemoMockRoutes.all(session: session));
      dio = Dio(BaseOptions(baseUrl: 'https://api.internal.local/'));
      dio.interceptors.add(
        MockApiInterceptor(
          registry,
          isEnabled: true,
          defaultDelay: Duration.zero,
        ),
      );
    });

    test('POST api/v1/auth/login returns raw data on 200', () async {
      final response = await dio.post<Map<String, dynamic>>(
        'api/v1/auth/login',
        data: {
          'username': AuthFormSeed.identifier,
          'password': AuthFormSeed.password,
        },
      );

      expect(response.statusCode, 200);
      final body = response.data!;
      expect(body.containsKey('success'), isFalse);
      expect(body['tokenType'], 'Bearer');
      expect(body['accessToken'], startsWith('demo-access-demo-'));
      expect((body['user'] as Map)['username'], AuthFormSeed.identifier);
    });

    test('POST api/v1/auth/login returns raw error on 400', () async {
      await expectLater(
        () => dio.post<void>(
          'api/v1/auth/login',
          data: {'username': '', 'password': ''},
        ),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'statusCode', 400)
              .having(
                (e) => (e.response?.data as Map)['code'],
                'code',
                'VALIDATION_ERROR',
              )
              .having(
                (e) => (e.response?.data as Map).containsKey('success'),
                'contains success',
                isFalse,
              ),
        ),
      );
    });

    test('GET api/v1/modules returns raw items map on 200', () async {
      session.modulePermissions = const [
        DemoModulePermission(code: 'orders', enabled: true, order: 1),
      ];

      final response = await dio.get<Map<String, dynamic>>('api/v1/modules');

      expect(response.statusCode, 200);
      final body = response.data!;
      expect(body.containsKey('success'), isFalse);
      final items = body['items'] as List;
      expect(items.length, 1);
      expect(items.first['code'], 'orders');
    });
  });
}
