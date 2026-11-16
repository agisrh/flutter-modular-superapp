import 'package:core_config/core_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class _FakeModuleWithServices extends FeatureModule {
  _FakeModuleWithServices(this._services);

  final List<ApiServiceSpec> _services;

  @override
  List<ApiServiceSpec> get apiServices => _services;

  @override
  Iterable<LocalizationsDelegate> get localizationsDelegates => const [];

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {}

  @override
  List<RouteBase> get routes => const [];
}

class _FakeModuleAnotherWithServices extends FeatureModule {
  _FakeModuleAnotherWithServices(this._services);

  final List<ApiServiceSpec> _services;

  @override
  List<ApiServiceSpec> get apiServices => _services;

  @override
  Iterable<LocalizationsDelegate> get localizationsDelegates => const [];

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {}

  @override
  List<RouteBase> get routes => const [];
}

void main() {
  group('ApiServiceRegistry', () {
    test('collects specs from multiple feature modules', () {
      final moduleA = _FakeModuleWithServices([
        const ApiServiceSpec(
          name: 'orders',
          auth: ApiAuthSpec.session(),
        ),
      ]);
      final moduleB = _FakeModuleAnotherWithServices([
        const ApiServiceSpec(
          name: 'reports_reporting',
          auth: ApiAuthSpec.session(),
        ),
      ]);

      final registry = ApiServiceRegistry.fromModules([moduleA, moduleB]);

      expect(registry.specs.length, 2);
      expect(registry.contains('orders'), isTrue);
      expect(registry.contains('reports_reporting'), isTrue);
      expect(registry.contains('unknown'), isFalse);
      expect(registry.findByName('orders')?.name, 'orders');
      expect(
          registry.findByName('REPORTS_REPORTING')?.name, 'reports_reporting');
    });

    test('throws StateError on duplicate service name mentioning both modules',
        () {
      final moduleA = _FakeModuleWithServices([
        const ApiServiceSpec(
          name: 'orders',
          auth: ApiAuthSpec.session(),
        ),
      ]);
      final moduleB = _FakeModuleAnotherWithServices([
        const ApiServiceSpec(
          name: 'orders',
          auth: ApiAuthSpec.session(),
        ),
      ]);

      expect(
        () => ApiServiceRegistry.fromModules([moduleA, moduleB]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('orders'),
              contains('_FakeModuleWithServices'),
              contains('_FakeModuleAnotherWithServices'),
            ),
          ),
        ),
      );
    });

    test('rejects invalid service names not matching ^[a-z][a-z0-9_]*\$', () {
      final invalidNames = [
        'Orders',
        'orders-service',
        '1orders',
        '_orders',
        'orders service',
        '',
      ];

      for (final invalid in invalidNames) {
        final module = _FakeModuleWithServices([
          ApiServiceSpec(
            name: invalid,
            auth: const ApiAuthSpec.session(),
          ),
        ]);

        expect(
          () => ApiServiceRegistry.fromModules([module]),
          throwsA(isA<ArgumentError>()),
          reason: 'Service name "$invalid" should be rejected',
        );
      }
    });

    test('accepts valid service names', () {
      final validNames = [
        'orders',
        'reports_reporting',
        'service123',
        'a_b_c_1',
      ];

      for (final valid in validNames) {
        expect(ApiServiceSpec.isValidName(valid), isTrue);
      }
    });

    test('direct constructor validates names and rejects duplicates', () {
      expect(
        () => ApiServiceRegistry([
          const ApiServiceSpec(
            name: 'valid_name',
            auth: ApiAuthSpec.session(),
          ),
          const ApiServiceSpec(
            name: 'valid_name',
            auth: ApiAuthSpec.session(),
          ),
        ]),
        throwsA(isA<StateError>()),
      );

      expect(
        () => ApiServiceRegistry([
          const ApiServiceSpec(
            name: 'InvalidName',
            auth: ApiAuthSpec.session(),
          ),
        ]),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
