import 'dart:convert';
import 'dart:io';

import 'package:demo_mode/demo_mode.dart';
import 'package:flutter_test/flutter_test.dart';

class _ConflictingModule extends DemoModule {
  _ConflictingModule({required this.moduleName, required this.moduleFixtures});

  final String moduleName;
  final Map<String, String> moduleFixtures;

  @override
  String get name => moduleName;

  @override
  Map<String, String> get fixtures => moduleFixtures;

  @override
  List<MockApiRoute> routes(DemoSessionState session, DemoJsonLoader loader) =>
      const [];
}

void main() {
  group('DemoJsonLoader', () {
    test('stays synced with reference JSON files under fixtures/json', () {
      final fixturesDir = Directory('fixtures/json');
      if (!fixturesDir.existsSync()) {
        // Fallback when test is invoked from repository root.
        final altDir = Directory('packages/dev/demo_mode/fixtures/json');
        expect(altDir.existsSync(), isTrue);
      }
      final root = fixturesDir.existsSync()
          ? fixturesDir
          : Directory('packages/dev/demo_mode/fixtures/json');

      final diskKeys = <String>{};
      for (final entity in root.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.json')) {
          final normalizedPath = entity.path.replaceAll('\\', '/');
          final marker = 'fixtures/json/';
          final key = normalizedPath.substring(
            normalizedPath.indexOf(marker) + marker.length,
          );
          diskKeys.add(key);
          expect(
            demoJsonFixtures.containsKey(key),
            isTrue,
            reason: 'Missing Dart fixture entry for $key',
          );
          expect(
            jsonDecode(demoJsonFixtures[key]!),
            equals(jsonDecode(entity.readAsStringSync())),
            reason: 'Fixture mismatch for $key',
          );
        }
      }
      expect(demoJsonFixtures.keys.toSet(), equals(diskKeys));
    });

    test(
      'returns a deep copy so caller mutations do not corrupt cached JSON',
      () async {
        final loader = DemoJsonLoader();

        final first = await loader.load('auth/login_200.json');
        first['accessToken'] = 'mutated';

        final second = await loader.load('auth/login_200.json');

        expect(second['accessToken'], 'demo-access-demo-1');
      },
    );

    test(
      'throws StateError when two modules provide duplicate fixture keys',
      () {
        final moduleA = _ConflictingModule(
          moduleName: 'module_a',
          moduleFixtures: {'shared/duplicate.json': '{"a": 1}'},
        );
        final moduleB = _ConflictingModule(
          moduleName: 'module_b',
          moduleFixtures: {'shared/duplicate.json': '{"b": 2}'},
        );

        expect(
          () => buildFixtureMap([moduleA, moduleB]),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('shared/duplicate.json'),
                contains('module_a'),
                contains('module_b'),
              ),
            ),
          ),
        );

        expect(
          () => DemoJsonLoader(modules: [moduleA, moduleB]),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('shared/duplicate.json'),
                contains('module_a'),
                contains('module_b'),
              ),
            ),
          ),
        );
      },
    );
  });
  group('demoModules registry', () {
    test(
        'contains exactly one auth module, one home module, and all module names are unique',
        () {
      final authModules = demoModules.where((m) => m.name == 'auth');
      expect(authModules.length, 1);
      expect(authModules.first, isA<AuthDemoModule>());

      final homeModules = demoModules.where((m) => m.name == 'home');
      expect(homeModules.length, 1);
      expect(homeModules.first, isA<HomeDemoModule>());

      final names = demoModules.map((m) => m.name).toList();
      expect(names.toSet().length, equals(names.length));
    });
  });
}
