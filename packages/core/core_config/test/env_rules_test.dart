import 'package:core_config/core_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fallback = 'https://api-dev.example.test';
  group('EnvRules.resolveBaseUrl', () {
    test('falls back to the development host outside release builds', () {
      expect(
        EnvRules.resolveBaseUrl('', fallback: fallback, strict: false),
        'https://api-dev.example.test/',
      );
    });

    test('fails in release builds when BASE_URL is missing', () {
      expect(
        () => EnvRules.resolveBaseUrl('  ', fallback: fallback, strict: true),
        throwsA(isA<EnvConfigException>()),
      );
    });

    test('adds a trailing slash and keeps an existing one', () {
      expect(
        EnvRules.resolveBaseUrl(
          'https://api.example.test',
          fallback: fallback,
          strict: true,
        ),
        'https://api.example.test/',
      );
      expect(
        EnvRules.resolveBaseUrl(
          'https://api.example.test/',
          fallback: fallback,
          strict: true,
        ),
        'https://api.example.test/',
      );
    });

    test(
      'rejects values that are not absolute http(s) URLs, even in debug',
      () {
        for (final bad in [
          'api.example.test',
          'ftp://api.example.test',
          'https://',
          '/relative',
        ]) {
          expect(
            () =>
                EnvRules.resolveBaseUrl(bad, fallback: fallback, strict: false),
            throwsA(isA<EnvConfigException>()),
            reason: bad,
          );
        }
      },
    );

    test('requires https in release builds but allows http in debug', () {
      expect(
        () => EnvRules.resolveBaseUrl(
          'http://10.0.2.2:8080',
          fallback: fallback,
          strict: true,
        ),
        throwsA(isA<EnvConfigException>()),
      );
      expect(
        EnvRules.resolveBaseUrl(
          'http://10.0.2.2:8080',
          fallback: fallback,
          strict: false,
        ),
        'http://10.0.2.2:8080/',
      );
    });
  });
  group('EnvRules.resolveFlavor', () {
    test('parses a known flavor', () {
      expect(
        EnvRules.resolveFlavor('production', strict: true),
        Flavor.production,
      );
    });

    test('defaults to development outside release builds', () {
      expect(EnvRules.resolveFlavor('', strict: false), Flavor.development);
      expect(EnvRules.resolveFlavor('typo', strict: false), Flavor.development);
    });

    test('fails in release builds when missing or unknown', () {
      expect(
        () => EnvRules.resolveFlavor('', strict: true),
        throwsA(isA<EnvConfigException>()),
      );
      expect(
        () => EnvRules.resolveFlavor('typo', strict: true),
        throwsA(isA<EnvConfigException>()),
      );
    });
  });
  group('EnvRules.resolveLocalBox', () {
    test('uses the configured name', () {
      expect(EnvRules.resolveLocalBox(' my_box ', strict: true), 'my_box');
    });

    test('falls back outside release builds and fails in release', () {
      expect(
        EnvRules.resolveLocalBox('', strict: false),
        EnvRules.defaultLocalBox,
      );
      expect(
        () => EnvRules.resolveLocalBox('', strict: true),
        throwsA(isA<EnvConfigException>()),
      );
    });
  });
  group('EnvRules.validate', () {
    test('reports every problem at once in release builds', () {
      final problems = EnvRules.validate(
        baseUrl: '',
        flavor: '',
        localBox: '',
        strict: true,
      );
      expect(problems, hasLength(3));
    });

    test('reports nothing for a complete release configuration', () {
      final problems = EnvRules.validate(
        baseUrl: 'https://api.example.test',
        flavor: 'production',
        localBox: 'app_prod_box',
        strict: true,
      );
      expect(problems, isEmpty);
    });

    test('demo builds do not need a backend URL but still need a flavor', () {
      final problems = EnvRules.validate(
        baseUrl: '',
        flavor: 'production',
        localBox: 'app_prod_box',
        strict: true,
        baseUrlStrict: false,
      );
      expect(problems, isEmpty);
    });

    test(
        'validates registered services and reports all problems together with service names',
        () {
      final serviceA = ApiServiceSpec(
        name: 'service_a',
        auth: const ApiAuthSpec.session(),
        baseUrls: {Flavor.production: 'http://insecure.test'},
      );
      final serviceB = ApiServiceSpec(
        name: 'service_b',
        auth: const ApiAuthSpec.session(),
        baseUrls: {Flavor.production: 'not-a-valid-url'},
      );
      final registry = ApiServiceRegistry([serviceA, serviceB]);

      final problems = EnvRules.validate(
        baseUrl: '',
        flavor: 'production',
        localBox: '',
        strict: true,
        serviceRegistry: registry,
      );

      expect(problems, hasLength(4));
      expect(problems.any((p) => p.contains('BASE_URL is not set.')), isTrue);
      expect(
        problems.any((p) => p.contains('LOCAL_STORAGE is not set.')),
        isTrue,
      );
      expect(
        problems.any(
          (p) =>
              p.contains('service_a') &&
              p.contains('must use https in release builds.'),
        ),
        isTrue,
      );
      expect(
        problems.any(
          (p) =>
              p.contains('service_b') &&
              p.contains('must be an absolute http(s) URL.'),
        ),
        isTrue,
      );
    });

    test(
      'reports empty static token in strict release builds requiring backend',
      () {
        final staticEmptySpec = ApiServiceSpec(
          name: 'partner_service',
          auth: const ApiAuthSpec.staticToken(token: ''),
          baseUrls: {Flavor.production: 'https://partner.example.test'},
        );
        final registry = ApiServiceRegistry([staticEmptySpec]);

        final problemsStrict = EnvRules.validate(
          baseUrl: 'https://api.example.test',
          flavor: 'production',
          localBox: 'app_prod_box',
          strict: true,
          baseUrlStrict: true,
          serviceRegistry: registry,
        );

        expect(problemsStrict, hasLength(1));
        expect(
          problemsStrict.first,
          contains('API service "partner_service" static token is not set.'),
        );

        // In debug / demo mode (baseUrlStrict: false), empty static token is ignored.
        final problemsDebug = EnvRules.validate(
          baseUrl: 'https://api.example.test',
          flavor: 'production',
          localBox: 'app_prod_box',
          strict: true,
          baseUrlStrict: false,
          serviceRegistry: registry,
        );
        expect(problemsDebug, isEmpty);
      },
    );
  });
}
