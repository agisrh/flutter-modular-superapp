import 'package:auth/auth.dart';
import 'package:core_api/core_api.dart';
import 'package:demo_mode/demo_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _FakeCoreApiService extends Fake implements CoreApiService {
  final List<Interceptor> added = [];

  @override
  void addInterceptor(
    Interceptor interceptor, {
    bool includeRefreshClient = true,
  }) {
    added.add(interceptor);
  }
}

class _FakeServiceClient extends Fake implements CoreApiService {
  _FakeServiceClient(this.dio);

  final Dio dio;

  @override
  void addInterceptor(
    Interceptor interceptor, {
    bool includeRefreshClient = true,
  }) {
    dio.interceptors.add(interceptor);
  }
}

class _FakeConfig {
  String demoValue = '';
}

class _FakeDemoModule extends DemoModule {
  bool seedCalled = false;

  @override
  String get name => 'fake';

  @override
  Map<String, String> get fixtures => {
        'fake/sample_200.json':
            r'{"success": true, "code": "OK", "message": "OK", "data": {"key": "fake_value"}, "meta": {}}',
      };

  @override
  List<MockApiRoute> routes(DemoSessionState session, DemoJsonLoader loader) =>
      [
        MockApiRoute(
          method: 'GET',
          path: 'api/v1/fake/sample',
          handler: (request) async {
            final payload = await loader.load('fake/sample_200.json');
            return MockApiResponse.ok(payload);
          },
        ),
      ];

  @override
  void seed(GetIt getIt) {
    seedCalled = true;
    if (getIt.isRegistered<_FakeConfig>()) {
      getIt<_FakeConfig>().demoValue = 'seeded_value';
    }
  }
}

void main() {
  test('install seeds auth autofill and attaches the mock interceptor', () {
    final api = _FakeCoreApiService();
    final config = AuthConfig();
    final getIt = GetIt.asNewInstance()
      ..registerSingleton<AuthConfig>(config)
      ..registerSingleton<CoreApiService>(api);

    DemoMode.install(getIt);

    expect(
        config.demoCredentials.identifier,
        config.identifier == LoginIdentifier.email
            ? contains('@')
            : DemoData.identifier);
    expect(config.demoCredentials.password, DemoData.password);
    expect(api.added.single, isA<MockApiInterceptor>());
  });

  test(
      'install with custom modules seeds each module, loads fixtures, and registers routes',
      () async {
    final api = _FakeCoreApiService();
    final fakeConfig = _FakeConfig();
    final getIt = GetIt.asNewInstance()
      ..registerSingleton<_FakeConfig>(fakeConfig)
      ..registerSingleton<CoreApiService>(api);

    final fakeModule = _FakeDemoModule();

    DemoMode.install(getIt, modules: [fakeModule]);

    expect(fakeModule.seedCalled, isTrue);
    expect(fakeConfig.demoValue, 'seeded_value');
    expect(api.added.length, 1);
    expect(api.added.single, isA<MockApiInterceptor>());

    final interceptor = api.added.single;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.internal.local/'));
    dio.interceptors.add(interceptor);

    final response = await dio.get<Map<String, dynamic>>('api/v1/fake/sample');
    expect(response.statusCode, 200);
    expect(response.data!['data']['key'], 'fake_value');
  });

  test(
      'requests through a registered service client are answered by mock after DemoMode.install',
      () async {
    ApiClientRegistry.instance.reset();
    final api = _FakeCoreApiService();
    final getIt = GetIt.asNewInstance()..registerSingleton<CoreApiService>(api);
    final fakeModule = _FakeDemoModule();

    final serviceDio =
        Dio(BaseOptions(baseUrl: 'https://reports.example.test/'));
    final serviceClient = _FakeServiceClient(serviceDio);
    ApiClientRegistry.instance.registerService('reports', serviceClient);

    DemoMode.install(getIt, modules: [fakeModule]);

    final response =
        await serviceDio.get<Map<String, dynamic>>('api/v1/fake/sample');
    expect(response.statusCode, 200);
    expect(response.data!['data']['key'], 'fake_value');

    ApiClientRegistry.instance.reset();
  });

  group('DemoMode.install envelope derivation', () {
    tearDown(() {
      ApiEnvelopes.reset();
      DemoEnvelope.reset();
    });

    test('uses explicit DemoEnvelope when provided', () {
      final api = _FakeCoreApiService();
      final getIt = GetIt.asNewInstance()
        ..registerSingleton<CoreApiService>(api);
      const customDemoEnvelope = RawDemoEnvelope();

      DemoMode.install(getIt, modules: [], envelope: customDemoEnvelope);

      expect(DemoEnvelope.current, same(customDemoEnvelope));
    });

    test('infers RawDemoEnvelope from active RawEnvelope', () {
      final api = _FakeCoreApiService();
      final getIt = GetIt.asNewInstance()
        ..registerSingleton<CoreApiService>(api);
      ApiEnvelopes.use(const RawEnvelope());

      DemoMode.install(getIt, modules: []);

      expect(DemoEnvelope.current, isA<RawDemoEnvelope>());
    });

    test('infers StandardDemoEnvelope from active StandardEnvelope', () {
      final api = _FakeCoreApiService();
      final getIt = GetIt.asNewInstance()
        ..registerSingleton<CoreApiService>(api);
      ApiEnvelopes.use(const StandardEnvelope());

      DemoMode.install(getIt, modules: []);

      expect(DemoEnvelope.current, isA<StandardDemoEnvelope>());
    });

    test('throws StateError for unknown ApiEnvelope when envelope is null', () {
      final api = _FakeCoreApiService();
      final getIt = GetIt.asNewInstance()
        ..registerSingleton<CoreApiService>(api);
      ApiEnvelopes.use(_UnknownApiEnvelope());

      expect(
        () => DemoMode.install(getIt, modules: []),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('DemoMode.install(envelope: ...)'),
          ),
        ),
      );
    });
  });
}

class _UnknownApiEnvelope extends Fake implements ApiEnvelope {}
