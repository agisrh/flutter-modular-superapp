import 'package:core_config/core_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveServiceBaseUrl', () {
    const globalBase = 'https://global.example.test/';

    test(
      'order of resolution: override takes precedence over flavor and global',
      () {
        const spec = ApiServiceSpec(
          name: 'reports',
          auth: ApiAuthSpec.session(),
          baseUrlOverride: 'https://override.example.test',
          baseUrls: {
            Flavor.development: 'https://dev-flavor.example.test',
            Flavor.production: 'https://prod-flavor.example.test',
          },
        );

        final result = resolveServiceBaseUrl(
          spec,
          Flavor.development,
          globalBase: globalBase,
          strict: false,
        );

        expect(result, 'https://override.example.test/');
      },
    );

    test(
        'order of resolution: per-flavor URL takes precedence over global when override is empty',
        () {
      const spec = ApiServiceSpec(
        name: 'reports',
        auth: ApiAuthSpec.session(),
        baseUrlOverride: '   ',
        baseUrls: {
          Flavor.development: 'https://dev-flavor.example.test',
          Flavor.production: 'https://prod-flavor.example.test',
        },
      );

      final resultDev = resolveServiceBaseUrl(
        spec,
        Flavor.development,
        globalBase: globalBase,
        strict: false,
      );
      final resultProd = resolveServiceBaseUrl(
        spec,
        Flavor.production,
        globalBase: globalBase,
        strict: true,
      );

      expect(resultDev, 'https://dev-flavor.example.test/');
      expect(resultProd, 'https://prod-flavor.example.test/');
    });

    test(
        'order of resolution: falls back to global base URL when no override or flavor URL matches',
        () {
      const spec = ApiServiceSpec(
        name: 'orders',
        auth: ApiAuthSpec.session(),
        baseUrls: {Flavor.production: 'https://orders-prod.example.test'},
      );

      final result = resolveServiceBaseUrl(
        spec,
        Flavor.development,
        globalBase: globalBase,
        strict: false,
      );

      expect(result, 'https://global.example.test/');
    });

    test('strict requires https for service URL', () {
      const insecureSpec = ApiServiceSpec(
        name: 'insecure_service',
        auth: ApiAuthSpec.session(),
        baseUrls: {Flavor.production: 'http://api.service.local'},
      );

      expect(
        () => resolveServiceBaseUrl(
          insecureSpec,
          Flavor.production,
          globalBase: globalBase,
          strict: true,
        ),
        throwsA(
          isA<EnvConfigException>().having(
            (e) => e.problems.first,
            'problems.first',
            allOf(
              contains('insecure_service'),
              contains('must use https in release builds.'),
            ),
          ),
        ),
      );

      expect(
        resolveServiceBaseUrl(
          insecureSpec,
          Flavor.production,
          globalBase: globalBase,
          strict: false,
        ),
        'http://api.service.local/',
      );
    });

    test('rejects values that are not absolute http(s) URLs', () {
      const badSpec = ApiServiceSpec(
        name: 'bad_url_service',
        auth: ApiAuthSpec.session(),
        baseUrls: {Flavor.development: 'ftp://files.service.local'},
      );

      expect(
        () => resolveServiceBaseUrl(
          badSpec,
          Flavor.development,
          globalBase: globalBase,
          strict: false,
        ),
        throwsA(
          isA<EnvConfigException>().having(
            (e) => e.problems.first,
            'problems.first',
            allOf(
              contains('bad_url_service'),
              contains('must be an absolute http(s) URL.'),
            ),
          ),
        ),
      );
    });
  });
}
