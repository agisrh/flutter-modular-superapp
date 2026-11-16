import 'dart:convert';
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
  group('menu metadata and interactive prompts', () {
    test('rejects duplicate menu ID when another feature already uses it', () {
      final first = scaffolder.add('orders', title: 'Orders');
      expect(first.success, isTrue);

      final second = scaffolder.add('orders', title: 'Orders 2');
      expect(second.success, isFalse);
      expect(second.message, contains('already exists'));

      repo.writeFile(
        'packages/features/reports/lib/src/reports_module.dart',
        '''
class ReportsModule extends FeatureModule {
  @override
  FeatureMenuEntry? get menuEntry => FeatureMenuEntry(
    id: 'duplicate_id',
    routePath: '/dup',
    icon: SolarIcons.box,
    color: Color(0xFF2563EB),
    titleBuilder: (_) => '',
    subtitleBuilder: (_) => '',
    descriptionBuilder: (_) => '',
  );
}
''',
      );

      final third = scaffolder.add('duplicate_id', title: 'Duplicate');
      expect(third.success, isFalse);
      expect(
          third.message,
          contains(
              'Menu ID "duplicate_id" is already used by module "reports"'));
      expect(repo.dirExists('packages/features/duplicate_id'), isFalse);
    });
    test(
        'quotes, backslashes, and newlines in menu text produce valid ARB without breaking JSON syntax',
        () {
      final result = scaffolder.add(
        'orders',
        title: 'Orders "Super" App',
        subtitle: r'Backslash \ path',
        description: 'Multi\nline\ndescription',
      );
      expect(result.success, isTrue);

      final idArbContent =
          repo.readFile('packages/features/orders/lib/l10n/orders_id.arb');
      final enArbContent =
          repo.readFile('packages/features/orders/lib/l10n/orders_en.arb');

      final idJson = jsonDecode(idArbContent) as Map<String, dynamic>;
      final enJson = jsonDecode(enArbContent) as Map<String, dynamic>;

      expect(idJson['ordersMenuTitle'], 'Orders "Super" App');
      expect(idJson['ordersMenuSubtitle'], r'Backslash \ path');
      expect(idJson['ordersMenuDescription'], 'Multi\nline\ndescription');

      expect(enJson['ordersMenuTitle'], 'Orders "Super" App');
      expect(enJson['ordersMenuSubtitle'], r'Backslash \ path');
      expect(enJson['ordersMenuDescription'], 'Multi\nline\ndescription');
    });
    test(
        '--order custom integer is written to module and default order increments by 10',
        () {
      final first = scaffolder.add(
        'first_feature',
        title: 'First',
        order: 35,
      );
      expect(first.success, isTrue);
      final firstModule = repo.readFile(
          'packages/features/first_feature/lib/src/first_feature_module.dart');
      expect(firstModule, contains('order: 35'));

      final second = scaffolder.add(
        'second_feature',
        title: 'Second',
      );
      expect(second.success, isTrue);
      final secondModule = repo.readFile(
          'packages/features/second_feature/lib/src/second_feature_module.dart');
      expect(secondModule, contains('order: 45'));
    });
  });
}
