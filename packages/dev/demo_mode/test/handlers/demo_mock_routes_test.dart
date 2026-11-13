import 'package:demo_mode/demo_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestPermissionModule extends DemoModule {
  @override
  String get name => 'test_perm';

  @override
  List<DemoModulePermission> get permissions => const [
        DemoModulePermission(code: 'test_module', enabled: true, order: 1),
      ];
}

void main() {
  group('DemoMockRoutes (backed by fixtures/json/*.json)', () {
    late DemoSessionState session;
    late MockApiRegistry registry;
    late Dio dio;

    setUp(() {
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

    test(
      'POST api/v1/auth/login loads JSON fixture and returns tokens + profile',
      () async {
        final response = await dio.post<Map<String, dynamic>>(
          'api/v1/auth/login',
          data: {
            'username': AuthFormSeed.identifier,
            'password': AuthFormSeed.password,
          },
        );

        final body = response.data!;
        final data = body['data'] as Map<String, dynamic>;
        final user = data['user'] as Map<String, dynamic>;
        final meta = body['meta'] as Map<String, dynamic>;

        expect(response.statusCode, 200);
        expect(body['success'], isTrue);
        expect(body['code'], 'OK');
        expect(data['tokenType'], 'Bearer');
        expect(data['accessToken'], startsWith('demo-access-demo-'));
        expect(data['refreshToken'], startsWith('demo-refresh-demo-'));
        expect(data['expiresIn'], 3600);
        expect(user['username'], AuthFormSeed.identifier);
        expect(user['avatarUrl'], isNull);
        expect(meta['requestId'], isNotEmpty);
        expect(DateTime.tryParse(meta['timestamp'] as String), isNotNull);
      },
    );

    test('POST api/v1/auth/login accepts the account email as identifier',
        () async {
      final response = await dio.post<Map<String, dynamic>>(
        'api/v1/auth/login',
        data: {
          'email': AuthFormSeed.primaryIdentifier(email: true),
          'password': AuthFormSeed.password,
        },
      );

      final data = response.data!['data'] as Map<String, dynamic>;
      expect(response.statusCode, 200);
      expect(data['accessToken'], startsWith('demo-access-demo-'));
    });

    test(
      'POST api/v1/auth/login returns 400 with field errors when blank',
      () async {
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
                  (e) => ((e.response?.data as Map)['errors'] as List).length,
                  'errors.length',
                  2,
                ),
          ),
        );
      },
    );

    test(
      'POST api/v1/auth/login returns 401 when credentials are wrong',
      () async {
        await expectLater(
          () => dio.post<void>(
            'api/v1/auth/login',
            data: {'username': AuthFormSeed.identifier, 'password': 'wrong'},
          ),
          throwsA(
            isA<DioException>()
                .having((e) => e.response?.statusCode, 'statusCode', 401)
                .having(
                  (e) => (e.response?.data as Map)['code'],
                  'code',
                  'INVALID_CREDENTIALS',
                ),
          ),
        );
      },
    );

    test(
      'POST api/v1/auth/refresh rotates tokens and rejects invalid token',
      () async {
        final loginRes = await dio.post<Map<String, dynamic>>(
          'api/v1/auth/login',
          data: {
            'username': AuthFormSeed.identifier,
            'password': AuthFormSeed.password,
          },
        );
        final firstRefresh =
            (loginRes.data!['data'] as Map<String, dynamic>)['refreshToken'];

        final refreshRes = await dio.post<Map<String, dynamic>>(
          'api/v1/auth/refresh',
          data: {'refreshToken': firstRefresh},
        );
        final refreshData = refreshRes.data!['data'] as Map<String, dynamic>;

        expect(refreshRes.statusCode, 200);
        expect(
          refreshData['accessToken'],
          startsWith('demo-access-demo-2'),
        );
        expect(
          refreshData['refreshToken'],
          startsWith('demo-refresh-demo-2'),
        );

        await expectLater(
          () => dio.post<void>(
            'api/v1/auth/refresh',
            data: {'refreshToken': 'invalid-token'},
          ),
          throwsA(
            isA<DioException>()
                .having((e) => e.response?.statusCode, 'statusCode', 401)
                .having(
                  (e) => (e.response?.data as Map)['code'],
                  'code',
                  'INVALID_REFRESH_TOKEN',
                ),
          ),
        );
      },
    );

    test(
      'GET api/v1/modules builds items from session.modulePermissions',
      () async {
        session.modulePermissions = const [
          DemoModulePermission(code: 'orders', enabled: true, order: 1),
          DemoModulePermission(code: 'reports', enabled: false, order: 2),
        ];

        final response = await dio.get<Map<String, dynamic>>('api/v1/modules');

        expect(response.statusCode, 200);
        final body = response.data!;
        expect(body['success'], isTrue);
        final items = body['data']['items'] as List;
        expect(items.length, 2);
        expect(items[0]['code'], 'orders');
        expect(items[0]['enabled'], isTrue);
        expect(items[0]['order'], 1);
        expect(items[1]['code'], 'reports');
        expect(items[1]['enabled'], isFalse);
        expect(items[1]['order'], 2);
      },
    );

    test(
      'GET api/v1/modules does not include modules without permissions',
      () async {
        session.modulePermissions = const [];
        final response = await dio.get<Map<String, dynamic>>('api/v1/modules');

        expect(response.statusCode, 200);
        final body = response.data!;
        expect(body['success'], isTrue);
        expect((body['data']['items'] as List), isEmpty);
      },
    );

    test(
      'GET api/v1/modules?scenario=empty returns 200 with empty items',
      () async {
        session.modulePermissions = const [
          DemoModulePermission(code: 'orders', enabled: true),
        ];

        final response = await dio.get<Map<String, dynamic>>(
          'api/v1/modules',
          queryParameters: {'scenario': 'empty'},
        );

        expect(response.statusCode, 200);
        final body = response.data!;
        expect(body['success'], isTrue);
        expect((body['data']['items'] as List), isEmpty);
      },
    );

    test('GET api/v1/modules?scenario=error returns 500 error', () async {
      await expectLater(
        () => dio.get<void>(
          'api/v1/modules',
          queryParameters: {'scenario': 'error'},
        ),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'statusCode', 500)
              .having(
                (e) => (e.response?.data as Map)['code'],
                'code',
                'MODULE_SERVICE_UNAVAILABLE',
              ),
        ),
      );
    });

    test(
        'GET api/v1/modules returns empty when activeAccount is emptyModulesIdentifier',
        () async {
      session.activeAccount = DemoScenarios.emptyModulesIdentifier;
      session.modulePermissions = const [
        DemoModulePermission(code: 'orders', enabled: true),
      ];

      final response = await dio.get<Map<String, dynamic>>('api/v1/modules');

      expect(response.statusCode, 200);
      final body = response.data!;
      expect(body['success'], isTrue);
      expect((body['data']['items'] as List), isEmpty);
    });

    test(
      'GET api/v1/modules returns 500 when activeAccount is errorModulesIdentifier',
      () async {
        session.activeAccount = DemoScenarios.errorModulesIdentifier;

        await expectLater(
          () => dio.get<void>('api/v1/modules'),
          throwsA(
            isA<DioException>()
                .having((e) => e.response?.statusCode, 'statusCode', 500)
                .having(
                  (e) => (e.response?.data as Map)['code'],
                  'code',
                  'MODULE_SERVICE_UNAVAILABLE',
                ),
          ),
        );
      },
    );

    test(
        'DemoMockRoutes.all aggregates permissions from active modules into session',
        () {
      final customModule = _TestPermissionModule();
      final customSession = DemoSessionState();
      DemoMockRoutes.all(session: customSession, modules: [customModule]);

      expect(customSession.modulePermissions.length, 1);
      expect(customSession.modulePermissions.first.code, 'test_module');
    });
  });
}
