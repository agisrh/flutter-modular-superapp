import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:setup/setup.dart';
import 'package:test/test.dart';

void main() {
  final root = p.normalize(p.join(Directory.current.path, '..', '..'));
  Map<String, dynamic> json(String name) =>
      jsonDecode(File(p.join(root, '.vscode', name)).readAsStringSync())
          as Map<String, dynamic>;

  group('launch.json', () {
    final configs = (json('launch.json')['configurations'] as List)
        .cast<Map<String, dynamic>>();

    test('has debug, profile and release for every flavor', () {
      expect(configs, hasLength(flavors.length * 3));
      for (final flavor in flavors) {
        final modes = configs
            .where((c) => (c['args'] as List).contains(flavor))
            .map((c) => c['flutterMode'] ?? 'debug')
            .toSet();
        expect(modes, {'debug', 'profile', 'release'}, reason: flavor);
      }
    });

    test('every configuration runs the entry and the config of its flavor', () {
      const entries = {
        'development': 'main_dev.dart',
        'staging': 'main_stg.dart',
        'production': 'main_prd.dart',
      };
      for (final c in configs) {
        final args = (c['args'] as List).cast<String>();
        final flavor = args[args.indexOf('--flavor') + 1];
        expect(c['program'], 'lib/entries/${entries[flavor]}',
            reason: c['name']);
        expect(args, contains('--dart-define-from-file=configs/$flavor.json'));
        expect(args, contains('--dart-define=FLAVOR=$flavor'));
        expect(c['cwd'], r'${workspaceFolder}/apps/main_app');
        expect(
            File(p.join(root, 'apps', 'main_app', c['program'] as String))
                .existsSync(),
            isTrue,
            reason: 'missing ${c['program']}');
      }
    });

    test('names are unique', () {
      final names = configs.map((c) => c['name']).toList();
      expect(names.toSet(), hasLength(names.length));
    });
  });

  test('settings point at the project Flutter SDK that the wizard installs',
      () {
    expect(json('settings.json')['dart.flutterSdkPath'], FinishSetup.sdkPath);
  });

  test('the Dart and Flutter extensions are recommended', () {
    expect(json('extensions.json')['recommendations'],
        containsAll(['Dart-Code.dart-code', 'Dart-Code.flutter']));
  });

  test('these files are not ignored, other VS Code files still are', () {
    final ignore = File(p.join(root, '.gitignore')).readAsStringSync();
    expect(ignore, contains('.vscode/*'));
    for (final name in ['launch.json', 'settings.json', 'extensions.json']) {
      expect(ignore, contains('!.vscode/$name'));
    }
  });
}
