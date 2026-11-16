import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _FakeStorage implements AppStorage {
  @override
  String accessToken = 'session-token';
  @override
  String refreshToken = '';
  @override
  String language = 'en';
  @override
  String fcmToken = '';
  @override
  String themeMode = 'system';
  @override
  bool hasSeenOnboarding = true;

  @override
  Future<void> init() async {}

  @override
  Future<void> logout() async {}
}

class _CountingInterceptor extends Interceptor {}

ApiServiceSpec _spec(
  String name, {
  Map<Flavor, String> urls = const {},
  String override = '',
  ApiAuthSpec auth = const ApiAuthSpec.none(),
}) {
  return ApiServiceSpec(
      name: name, baseUrls: urls, baseUrlOverride: override, auth: auth);
}

void main() {
  late GetIt getIt;
  late ApiClientRegistry clients;
  late _FakeStorage storage;

  setUp(() {
    getIt = GetIt.asNewInstance();
    clients = ApiClientRegistry();
    clients.reset();
    storage = _FakeStorage();
  });

  tearDown(() => clients.reset());

  void register(List<ApiServiceSpec> specs, {bool strict = false}) {
    registerApiServices(
      getIt,
      ApiServiceRegistry(specs),
      storage: storage,
      globalBaseUrl: 'https://auth.example.test/',
      flavor: Flavor.production,
      strict: strict,
      clients: clients,
    );
  }

  group('registerApiServices', () {
    test(
        'registers a named client per spec in GetIt and in the client registry',
        () {
      register([_spec('reports'), _spec('orders')]);

      expect(getIt<CoreApiService>(instanceName: 'reports'),
          same(clients.byName('reports')));
      expect(getIt<CoreApiService>(instanceName: 'orders'),
          same(clients.byName('orders')));
      expect(clients.services.keys, containsAll(['reports', 'orders']));
    });

    test('registers nothing when no feature declares a service', () {
      register(const []);

      expect(clients.services, isEmpty);
      expect(
          getIt.isRegistered<CoreApiService>(instanceName: 'reports'), isFalse);
    });

    test(
        'resolves the base URL from the override, then the flavor URL, then the global URL',
        () {
      register([
        _spec('overridden',
            override: 'https://override.example.test',
            urls: {Flavor.production: 'https://flavor.example.test'}),
        _spec('flavored',
            urls: {Flavor.production: 'https://flavor.example.test'}),
        _spec('fallback'),
      ]);

      expect(clients.byName('overridden')!.baseUrl,
          'https://override.example.test/');
      expect(
          clients.byName('flavored')!.baseUrl, 'https://flavor.example.test/');
      expect(clients.byName('fallback')!.baseUrl, 'https://auth.example.test/');
    });

    test('maps the auth type of the spec onto the client', () {
      register([
        _spec('none'),
        _spec('session', auth: const ApiAuthSpec.session()),
        _spec('static',
            auth: const ApiAuthSpec.staticToken(token: 'static-token')),
      ]);

      expect(
          clients.byName('none')!.authInterceptor?.auth?.tokens.current ?? '',
          isEmpty);
      expect(clients.byName('session')!.authInterceptor!.auth!.tokens.current,
          'session-token');
      expect(clients.byName('static')!.authInterceptor!.auth!.tokens.current,
          'static-token');
    });

    test(
        'a service registered after addInterceptor also receives the interceptor',
        () {
      final interceptor = _CountingInterceptor();
      clients.addInterceptor(interceptor);

      register([_spec('late')]);

      expect(clients.byName('late')!.dio.interceptors, contains(interceptor));
    });

    test('fails in strict mode when a resolved URL is not https', () {
      expect(
        () => register([
          _spec('plain',
              urls: {Flavor.production: 'http://insecure.example.test'})
        ], strict: true),
        throwsA(isA<EnvConfigException>()),
      );
    });
  });

  group('ApiServiceRegistry', () {
    test('rejects two specs with the same name before anything is registered',
        () {
      expect(() => ApiServiceRegistry([_spec('dup'), _spec('dup')]),
          throwsStateError);
      expect(clients.services, isEmpty);
    });
  });
}
