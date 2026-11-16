import 'dart:convert';
import 'dart:io';
import 'package:feature_cli/feature_cli.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('Step F: SolarIconValidator with injected lookup', () {
    test('validates icon against injected lookup successfully', () {
      final mockIcons = {'widget2', 'box', 'user', 'home2'};
      var lookupCalled = false;

      expect(
        () => SolarIconValidator.validate(
          'box',
          repoRoot: '/fake/root',
          iconLookup: (root) {
            lookupCalled = true;
            expect(root, equals('/fake/root'));
            return mockIcons;
          },
        ),
        returnsNormally,
      );
      expect(lookupCalled, isTrue);
    });

    test('throws ArgumentError with closest suggestion on unknown icon', () {
      final mockIcons = {'widget2', 'box', 'user', 'home2'};

      expect(
        () => SolarIconValidator.validate(
          'boxx',
          repoRoot: '/fake/root',
          iconLookup: (_) => mockIcons,
        ),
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

    test('levenshtein distance calculates correctly', () {
      expect(SolarIconValidator.levenshtein('', ''), equals(0));
      expect(SolarIconValidator.levenshtein('box', 'box'), equals(0));
      expect(SolarIconValidator.levenshtein('box', 'boxx'), equals(1));
      expect(SolarIconValidator.levenshtein('kitten', 'sitting'), equals(3));
    });

    test('findClosest returns target when candidates list is empty', () {
      expect(SolarIconValidator.findClosest('unknown', []), equals('unknown'));
    });

    test(
        'package config inspection discovers declarations from package_config.json',
        () {
      final tempRepo = Directory.systemTemp.createTempSync('icon_test_');
      addTearDown(() {
        if (tempRepo.existsSync()) tempRepo.deleteSync(recursive: true);
      });

      // Structure:
      // apps/main_app/.dart_tool/package_config.json
      // fake_solar/lib/src/icons.dart
      final mainAppDartTool =
          Directory(p.join(tempRepo.path, 'apps', 'main_app', '.dart_tool'))
            ..createSync(recursive: true);
      final solarLibDir =
          Directory(p.join(tempRepo.path, 'fake_solar', 'lib', 'src'))
            ..createSync(recursive: true);

      File(p.join(solarLibDir.path, 'icons.dart')).writeAsStringSync('''
class SolarIcons {
  static const String bell = 'bell';
  static const String calendar = 'calendar';
}
''');

      File(p.join(mainAppDartTool.path, 'package_config.json'))
          .writeAsStringSync(jsonEncode({
        'configVersion': 2,
        'packages': [
          {
            'name': 'solar_iconkit',
            'rootUri': '../../../fake_solar',
            'packageUri': 'lib/',
          },
        ],
      }));

      final icons = SolarIconValidator.loadValidIcons(tempRepo.path);
      expect(icons, isNotNull);
      expect(icons, contains('bell'));
      expect(icons, contains('calendar'));
      expect(icons, isNot(contains('box')));

      expect(
        () => SolarIconValidator.validate('bell', repoRoot: tempRepo.path),
        returnsNormally,
      );
      expect(
        () => SolarIconValidator.validate('belll', repoRoot: tempRepo.path),
        throwsA(isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('Did you mean "bell"?'),
        )),
      );
    });
  });
}
