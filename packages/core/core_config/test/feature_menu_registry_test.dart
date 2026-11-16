import 'package:core_config/core_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class _FakeModuleA extends FeatureModule {
  _FakeModuleA(this.entry);

  final FeatureMenuEntry? entry;

  @override
  FeatureMenuEntry? get menuEntry => entry;

  @override
  Iterable<LocalizationsDelegate> get localizationsDelegates => const [];

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {}

  @override
  List<RouteBase> get routes => const [];
}

class _FakeModuleB extends FeatureModule {
  _FakeModuleB(this.entry);

  final FeatureMenuEntry? entry;

  @override
  FeatureMenuEntry? get menuEntry => entry;

  @override
  Iterable<LocalizationsDelegate> get localizationsDelegates => const [];

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {}

  @override
  List<RouteBase> get routes => const [];
}

FeatureMenuEntry _createEntry(
  String id, {
  int order = 0,
  MenuAccess access = MenuAccess.permission,
}) {
  return FeatureMenuEntry(
    id: id,
    routePath: '/$id',
    icon: 'box',
    color: const Color(0xFF2563EB),
    order: order,
    access: access,
    titleBuilder: (_) => id,
    subtitleBuilder: (_) => id,
    descriptionBuilder: (_) => id,
  );
}

void main() {
  group('FeatureMenuRegistry', () {
    test('normalizes id case and whitespace for contains and findById', () {
      final entry = _createEntry(' Orders ');
      final registry = FeatureMenuRegistry([entry]);

      expect(registry.contains('orders'), isTrue);
      expect(registry.contains('ORDERS'), isTrue);
      expect(registry.contains('  orders  '), isTrue);
      expect(registry.contains('unknown'), isFalse);

      final found = registry.findById('  ORDERS  ');
      expect(found, isNotNull);
      expect(found?.id, ' Orders ');
      expect(found?.normalizedId, 'orders');

      expect(registry.findById('unknown'), isNull);
    });

    test('fromModules collects non-null menu entries from modules', () {
      final moduleA = _FakeModuleA(_createEntry('orders'));
      final moduleB = _FakeModuleB(null);

      final registry = FeatureMenuRegistry.fromModules([moduleA, moduleB]);

      expect(registry.entries.length, 1);
      expect(registry.contains('orders'), isTrue);
    });

    test(
        'fromModules throws StateError on duplicate menu id mentioning both modules',
        () {
      final moduleA = _FakeModuleA(_createEntry('orders'));
      final moduleB = _FakeModuleB(_createEntry('ORDERS'));

      expect(
        () => FeatureMenuRegistry.fromModules([moduleA, moduleB]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('orders'),
              contains('_FakeModuleA'),
              contains('_FakeModuleB'),
            ),
          ),
        ),
      );
    });

    test('MenuAccess default is permission', () {
      final entry = _createEntry('test');
      expect(entry.access, MenuAccess.permission);

      final publicEntry =
          _createEntry('public_test', access: MenuAccess.public);
      expect(publicEntry.access, MenuAccess.public);
    });
  });
}
