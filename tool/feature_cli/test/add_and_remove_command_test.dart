import 'dart:io';
import 'package:feature_cli/feature_cli.dart';
import 'package:test/test.dart';

import 'helpers/test_repo.dart';

void main() {
  late TestRepo repo;
  late FeatureScaffolder scaffolder;
  setUp(() {
    repo = TestRepo.create();
    final testIcons = {
      'widget2',
      'box',
      'lockPassword',
      'user',
      'home2',
      'bell',
      'gps',
      'camera',
    };
    scaffolder = repo.createScaffolder(iconLookup: (_) => testIcons);
  });
  tearDown(() {
    repo.dispose();
  });
  group('add command', () {
    test('creates expected files and fills markers', () {
      final result = scaffolder.add('orders', title: 'Orders');

      expect(result.success, isTrue);
      expect(result.message, contains('Feature "orders" added successfully'));

      // Check feature package files exist
      expect(repo.fileExists('packages/features/orders/pubspec.yaml'), isTrue);
      expect(repo.fileExists('packages/features/orders/l10n.yaml'), isTrue);
      expect(
          repo.fileExists('packages/features/orders/lib/orders.dart'), isTrue);
      expect(
        repo.fileExists('packages/features/orders/lib/src/orders_module.dart'),
        isTrue,
      );
      expect(
        repo.fileExists(
            'packages/features/orders/lib/src/presentation/routes/orders_routes.dart'),
        isTrue,
      );
      expect(
        repo.fileExists(
            'packages/features/orders/lib/src/presentation/pages/orders_page.dart'),
        isTrue,
      );

      // Check demo_mode files exist
      expect(
        repo.fileExists(
            'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module.dart'),
        isTrue,
      );
      expect(
        repo.fileExists(
            'packages/dev/demo_mode/lib/src/modules/orders/orders_mock_handlers.dart'),
        isTrue,
      );
      expect(
        repo.fileExists(
            'packages/dev/demo_mode/fixtures/json/orders/items_200.json'),
        isTrue,
      );
      expect(
        repo.fileExists(
            'packages/dev/demo_mode/test/handlers/orders_mock_handlers_test.dart'),
        isTrue,
      );

      // Check markers filled in app_modules.dart
      final appModules = repo.readFile('apps/main_app/lib/app_modules.dart');
      expect(appModules, contains("import 'package:orders/orders.dart';"));
      expect(appModules, contains('OrdersModule(),'));

      // Check markers filled in main_app/pubspec.yaml
      final mainPubspec = repo.readFile('apps/main_app/pubspec.yaml');
      expect(mainPubspec,
          contains('orders:\n    path: ../../packages/features/orders'));

      // Check markers filled in demo_modules.dart
      final demoModules =
          repo.readFile('packages/dev/demo_mode/lib/src/demo_modules.dart');
      expect(
        demoModules,
        contains(
            "import 'package:demo_mode/src/modules/orders/orders_demo_module.dart';"),
      );
      expect(demoModules, contains('OrdersDemoModule(),'));

      // Without --seed, demo_mode/pubspec.yaml must NOT have orders dependency
      final demoPubspec = repo.readFile('packages/dev/demo_mode/pubspec.yaml');
      expect(demoPubspec, isNot(contains('orders:')));

      // Exactly one demo module file, no _seed.dart file
      expect(
        repo.fileExists(
            'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module_seed.dart'),
        isFalse,
      );
      final demoModule = repo.readFile(
          'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module.dart');
      expect(demoModule, contains('void seed(GetIt getIt) {}'));
      expect(demoModule, isNot(contains('package:orders/orders.dart')));

      // lib/orders.dart must not export config without --seed
      final libOrders =
          repo.readFile('packages/features/orders/lib/orders.dart');
      expect(libOrders, isNot(contains('orders_config.dart')));

      // Test helper mocks must not have unused core_api import
      final mocks = repo
          .readFile('packages/features/orders/test/helpers/orders_mocks.dart');
      expect(
          mocks, isNot(contains("import 'package:core_api/core_api.dart';")));

      // Repository test must not use non-existent ServerException
      final repoTest = repo.readFile(
          'packages/features/orders/test/data/orders_repository_impl_test.dart');
      expect(repoTest, isNot(contains('ServerException')));

      // Bloc test must use positional ServerFailure message
      final blocTest = repo.readFile(
          'packages/features/orders/test/presentation/bloc/orders_bloc_test.dart');
      expect(blocTest, isNot(contains('ServerFailure(message:')));
      expect(blocTest, contains("ServerFailure('Failed to load')"));
    });

    test(
        'add --seed generates single demo module with config seeding and exports config',
        () {
      final result = scaffolder.add('orders', seed: true, title: 'Orders');
      expect(result.success, isTrue);

      // Exactly one demo module file, no _seed.dart file
      expect(
        repo.fileExists(
            'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module_seed.dart'),
        isFalse,
      );
      final demoModule = repo.readFile(
          'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module.dart');
      expect(demoModule, contains('void seed(GetIt getIt) {'));
      expect(demoModule, contains('OrdersConfig'));
      expect(demoModule, contains("import 'package:orders/orders.dart';"));

      // lib/orders.dart exports orders_config.dart
      final libOrders =
          repo.readFile('packages/features/orders/lib/orders.dart');
      expect(libOrders, contains("export 'src/config/orders_config.dart';"));

      // orders_config.dart exists and declares OrdersConfig
      final config = repo.readFile(
          'packages/features/orders/lib/src/config/orders_config.dart');
      expect(config, contains('class OrdersConfig'));
    });

    test('--dry-run does not write anything', () {
      final beforeSnapshot = repo.takeSnapshot();

      final result = scaffolder.add('orders', dryRun: true, title: 'Orders');

      expect(result.success, isTrue);
      expect(result.message, contains('[dry-run] Would create files'));

      final afterSnapshot = repo.takeSnapshot();
      expect(afterSnapshot.keys, equals(beforeSnapshot.keys));
      for (final key in beforeSnapshot.keys) {
        expect(afterSnapshot[key], equals(beforeSnapshot[key]));
      }
    });

    test('rejects existing feature name with clear message', () {
      final first = scaffolder.add('orders', title: 'Orders');
      expect(first.success, isTrue);

      final second = scaffolder.add('orders', title: 'Orders');
      expect(second.success, isFalse);
      expect(second.message, contains('already exists'));
    });

    test('rejects reserved package names', () {
      final result = scaffolder.add('auth', title: 'Auth');
      expect(result.success, isFalse);
      expect(
          result.message, contains('Cannot use reserved package name "auth"'));
    });

    test('rejects invalid names', () {
      expect(
          () => scaffolder.add('InvalidName'), throwsA(isA<ArgumentError>()));
      expect(() => scaffolder.add('has-hyphen'), throwsA(isA<ArgumentError>()));
      expect(() => scaffolder.add('123number'), throwsA(isA<ArgumentError>()));
    });

    test('templates produce consistent code with no remaining {{ in output',
        () {
      final result = scaffolder.add('container_log', title: 'Container Log');
      expect(result.success, isTrue);

      final featureDir = Directory(repo.path);
      for (final entity in featureDir.listSync(recursive: true)) {
        if (entity is File && !entity.path.contains('/tool/feature_cli/')) {
          final content = entity.readAsStringSync();
          expect(
            content.contains('{{'),
            isFalse,
            reason:
                'File ${entity.path} contains unresolved template placeholder',
          );
        }
      }
    });

    test('fails without writing files when markers are broken/missing', () {
      // Break app_modules.dart
      repo.writeFile('apps/main_app/lib/app_modules.dart', '// broken file');
      final beforeSnapshot = repo.takeSnapshot();

      final result = scaffolder.add('orders', title: 'Orders');

      expect(result.success, isFalse);
      expect(result.message, contains('marker'));
      expect(repo.dirExists('packages/features/orders'), isFalse);

      final afterSnapshot = repo.takeSnapshot();
      expect(afterSnapshot.keys, equals(beforeSnapshot.keys));
    });
  });
  group('remove command', () {
    test('rejects core feature "auth" without --force', () {
      final result = scaffolder.remove('auth');
      expect(result.success, isFalse);
      expect(result.message,
          contains('Cannot remove core feature "auth" without --force'));
    });

    test('rejects feature if another package imports or depends on it', () {
      scaffolder.add('orders', title: 'Orders');

      // Add dummy package that imports orders
      repo.writeFile(
        'packages/features/other/lib/other.dart',
        "import 'package:orders/orders.dart';",
      );

      final result = scaffolder.remove('orders');
      expect(result.success, isFalse);
      expect(result.message, contains('other packages depend on or import it'));
    });

    test('--dry-run does not delete or modify anything', () {
      scaffolder.add('orders', title: 'Orders');
      final beforeSnapshot = repo.takeSnapshot();

      final result = scaffolder.remove('orders', dryRun: true);

      expect(result.success, isTrue);
      expect(result.message, contains('[dry-run] Would remove feature'));

      final afterSnapshot = repo.takeSnapshot();
      expect(afterSnapshot.keys, equals(beforeSnapshot.keys));
      for (final key in beforeSnapshot.keys) {
        expect(afterSnapshot[key], equals(beforeSnapshot[key]));
      }
    });

    test(
        'remove succeeds when repo contains binary files (e.g. PNGs in ios/assets)',
        () {
      // Add fake binary files with non-UTF8 bytes in ios and assets
      repo.writeBytes(
          'apps/main_app/ios/Runner/Assets.xcassets/AppIcon.appiconset/icon.png',
          [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0xFF, 0xFE, 0xFD]);
      repo.writeBytes('packages/features/auth/assets/logo.png',
          [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46]);

      scaffolder.add('orders', title: 'Orders');
      final result = scaffolder.remove('orders');

      expect(result.success, isTrue);
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
  });
}
