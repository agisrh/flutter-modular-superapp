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
  group('round-trip byte-by-byte', () {
    test('add then remove restores the entire tree byte-by-byte', () {
      final initialSnapshot = repo.takeSnapshot();

      final addResult = scaffolder.add('orders', title: 'Orders');
      expect(addResult.success, isTrue);

      final removeResult = scaffolder.remove('orders');
      expect(removeResult.success, isTrue);

      final finalSnapshot = repo.takeSnapshot();
      expect(finalSnapshot.keys.toSet(), equals(initialSnapshot.keys.toSet()));

      for (final path in initialSnapshot.keys) {
        expect(
          finalSnapshot[path],
          equals(initialSnapshot[path]),
          reason: 'File $path changed after round-trip add/remove',
        );
      }
    });

    test('add --seed then remove restores the entire tree byte-by-byte', () {
      final initialSnapshot = repo.takeSnapshot();

      final addResult = scaffolder.add('orders', seed: true, title: 'Orders');
      expect(addResult.success, isTrue);

      // Verify seed was added
      final demoPubspec = repo.readFile('packages/dev/demo_mode/pubspec.yaml');
      expect(demoPubspec, contains('orders:\n    path: ../../features/orders'));
      expect(
        repo.fileExists(
            'packages/features/orders/lib/src/config/orders_config.dart'),
        isTrue,
      );

      final removeResult = scaffolder.remove('orders');
      expect(removeResult.success, isTrue);

      final finalSnapshot = repo.takeSnapshot();
      expect(finalSnapshot.keys.toSet(), equals(initialSnapshot.keys.toSet()));

      for (final path in initialSnapshot.keys) {
        expect(
          finalSnapshot[path],
          equals(initialSnapshot[path]),
          reason: 'File $path changed after round-trip add/remove with --seed',
        );
      }
    });

    test('add --no-menu then remove restores the entire tree byte-by-byte', () {
      final initialSnapshot = repo.takeSnapshot();

      final addResult = scaffolder.add('orders', noMenu: true);
      expect(addResult.success, isTrue);

      final removeResult = scaffolder.remove('orders');
      expect(removeResult.success, isTrue);

      final finalSnapshot = repo.takeSnapshot();
      expect(finalSnapshot.keys.toSet(), equals(initialSnapshot.keys.toSet()));

      for (final path in initialSnapshot.keys) {
        expect(
          finalSnapshot[path],
          equals(initialSnapshot[path]),
          reason:
              'File $path changed after round-trip add/remove with --no-menu',
        );
      }
    });
  });
}
