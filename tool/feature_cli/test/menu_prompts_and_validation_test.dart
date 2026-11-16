import 'dart:convert';
import 'dart:io';
import 'package:feature_cli/feature_cli.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers/mock_prompter.dart';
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
    test(
        'interactive mode prompts in sequence: repeats empty title, accepts empty subtitle',
        () {
      final prompter = MockPrompter(
        answers: [
          '', // empty title
          'Orders', // title
          '', // subtitle (empty accepted)
          'Container monitoring', // description
          'box', // icon
          '2563EB', // color
          'permission', // access
          '10', // order
          'N', // Separate API host?
        ],
        hasTerminal: true,
      );

      final result = scaffolder.add('orders', prompter: prompter);
      expect(result.success, isTrue);

      // Verify prompt sequence
      expect(prompter.promptsAsked, [
        'Menu title',
        'Menu title',
        'Menu subtitle (optional)',
        'Menu description (optional)',
        'Menu icon (SolarIcons)',
        'Hex color',
        'Menu access (public/permission)',
        'Menu order',
        'Use a separate API host for this feature? (y/N)',
      ]);

      // Check generated module file
      final module =
          repo.readFile('packages/features/orders/lib/src/orders_module.dart');
      expect(module, contains("id: 'orders'"));
      expect(module, contains('icon: SolarIcons.box'));
      expect(module, contains('color: const Color(0xFF2563EB)'));
      expect(module, contains('order: 10'));
      expect(module, contains('access: MenuAccess.permission'));
      expect(module, contains('context.ordersL10n.ordersMenuTitle'));
      expect(module, contains('context.ordersL10n.ordersMenuSubtitle'));
      expect(module, contains('context.ordersL10n.ordersMenuDescription'));

      // Check ARB files
      final idArb = jsonDecode(
              repo.readFile('packages/features/orders/lib/l10n/orders_id.arb'))
          as Map<String, dynamic>;
      expect(idArb['ordersMenuTitle'], 'Orders');
      expect(idArb['ordersMenuSubtitle'], '');
      expect(idArb['ordersMenuDescription'], 'Container monitoring');

      final enArb = jsonDecode(
              repo.readFile('packages/features/orders/lib/l10n/orders_en.arb'))
          as Map<String, dynamic>;
      expect(enArb['ordersMenuTitle'], 'Orders');

      // Check demo module permissions
      final demoModule = repo.readFile(
          'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module.dart');
      expect(demoModule, contains("DemoModulePermission(code: 'orders')"));

      // Check notice about translating EN
      expect(result.message, contains('translate it in the en arb file'));
    });
    test(
        'partial flags use defaults without prompting (partial flags do not prompt)',
        () {
      final prompter = MockPrompter(
        answers: ['N'],
        hasTerminal: true,
      );

      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        description: 'Flagged description',
        color: '2563EB',
        order: 50,
        prompter: prompter,
      );

      expect(result.success, isTrue);
      expect(prompter.promptsAsked, [
        'Use a separate API host for this feature? (y/N)',
      ]);

      final module =
          repo.readFile('packages/features/orders/lib/src/orders_module.dart');
      expect(module, contains("id: 'orders'"));
      expect(module, contains('icon: SolarIcons.widget2'));
      expect(module, contains('color: const Color(0xFF2563EB)'));
      expect(module, contains('order: 50'));
      expect(module, contains('access: MenuAccess.permission'));
    });
    test(
        'non-terminal mode without --title fails and mentions --title or --no-menu',
        () {
      final prompter = MockPrompter(answers: [], hasTerminal: false);
      final result = scaffolder.add('orders', prompter: prompter);

      expect(result.success, isFalse);
      expect(result.message, contains('--title'));
      expect(result.message, contains('--no-menu'));
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
    test(
        'EOF on prompter input triggers controlled failure mentioning --title or --no-menu',
        () {
      final prompter = MockPrompter(eof: true);
      final result = scaffolder.add('orders', prompter: prompter);

      expect(result.success, isFalse);
      expect(result.message.toLowerCase(), contains('input ended'));
      expect(result.message, contains('--title'));
      expect(result.message, contains('--no-menu'));
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
    test('EOF mid-prompts triggers controlled failure and writes nothing', () {
      final prompter = MockPrompter(answers: ['Orders'], eof: true);
      final result = scaffolder.add('orders', prompter: prompter);

      expect(result.success, isFalse);
      expect(result.message.toLowerCase(), contains('input ended'));
      expect(result.message, contains('--title'));
      expect(result.message, contains('--no-menu'));
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
    test('--no-menu skips all menu metadata, menuEntry, and demo permissions',
        () {
      final result = scaffolder.add('orders', noMenu: true);
      expect(result.success, isTrue);

      final module =
          repo.readFile('packages/features/orders/lib/src/orders_module.dart');
      expect(module, isNot(contains('menuEntry')));
      expect(module, isNot(contains('FeatureMenuEntry')));
      expect(module, isNot(contains('solar_iconkit.dart')));

      final demoModule = repo.readFile(
          'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module.dart');
      expect(demoModule, isNot(contains('DemoModulePermission')));

      final idArb =
          repo.readFile('packages/features/orders/lib/l10n/orders_id.arb');
      expect(idArb, isNot(contains('ordersMenuTitle')));

      expect(
          result.message, isNot(contains('translate it in the en arb file')));
    });
    test(
        '--access public sets MenuAccess.public and generates no demo permissions',
        () {
      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        access: 'public',
      );
      expect(result.success, isTrue);

      final module =
          repo.readFile('packages/features/orders/lib/src/orders_module.dart');
      expect(module, contains('access: MenuAccess.public'));

      final demoModule = repo.readFile(
          'packages/dev/demo_mode/lib/src/modules/orders/orders_demo_module.dart');
      expect(demoModule, isNot(contains('DemoModulePermission')));
    });
    test(
        'invalid icon suggests closest matching SolarIcons name via edit distance',
        () {
      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        icon: 'boxs',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('Unknown icon "boxs" in SolarIcons'));
      expect(result.message, contains('Did you mean "box"?'));
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
    test(
        'SolarIconValidator inspects child packages when root config lacks solar_iconkit',
        () {
      final fakeRepo = Directory.systemTemp.createTempSync('icon_test_repo_');
      addTearDown(() {
        if (fakeRepo.existsSync()) fakeRepo.deleteSync(recursive: true);
      });

      // 1. Root .dart_tool/package_config.json WITHOUT solar_iconkit
      final rootDartTool = Directory(p.join(fakeRepo.path, '.dart_tool'))
        ..createSync(recursive: true);
      File(p.join(rootDartTool.path, 'package_config.json'))
          .writeAsStringSync(jsonEncode({
        'configVersion': 2,
        'packages': [
          {'name': 'melos', 'rootUri': '../', 'packageUri': 'lib/'},
        ],
      }));

      // 2. Child package apps/main_app/.dart_tool/package_config.json WITH solar_iconkit
      final mainAppDartTool =
          Directory(p.join(fakeRepo.path, 'apps', 'main_app', '.dart_tool'))
            ..createSync(recursive: true);
      final fakeSolarKitDir =
          Directory(p.join(fakeRepo.path, 'fake_solar_kit', 'lib', 'src'))
            ..createSync(recursive: true);
      File(p.join(fakeSolarKitDir.path, 'solar_iconkit_data.g.dart'))
          .writeAsStringSync('''
class SolarIconsData {
  static const String box = 'box';
  static const String widget2 = 'widget2';
  static const String lockPassword = 'lockPassword';
}
''');

      File(p.join(mainAppDartTool.path, 'package_config.json'))
          .writeAsStringSync(jsonEncode({
        'configVersion': 2,
        'packages': [
          {
            'name': 'solar_iconkit',
            'rootUri': '../../../fake_solar_kit',
            'packageUri': 'lib/',
          },
        ],
      }));

      final icons = SolarIconValidator.loadValidIcons(fakeRepo.path);
      expect(icons, isNotNull);
      expect(icons, contains('box'));
      expect(icons, contains('widget2'));
      expect(icons, contains('lockPassword'));
      expect(icons, isNot(contains('boxx')));

      expect(() => SolarIconValidator.validate('box', repoRoot: fakeRepo.path),
          returnsNormally);

      expect(
        () => SolarIconValidator.validate('boxx', repoRoot: fakeRepo.path),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('Unknown icon "boxx" in SolarIcons'),
              contains('Did you mean "box"?'),
            ),
          ),
        ),
      );
    });
    test('invalid color hex is rejected before writing files', () {
      final result = scaffolder.add(
        'orders',
        title: 'Orders',
        color: 'invalid-hex',
      );
      expect(result.success, isFalse);
      expect(result.message, contains('Invalid color hex "invalid-hex"'));
      expect(repo.dirExists('packages/features/orders'), isFalse);
    });
  });
}
