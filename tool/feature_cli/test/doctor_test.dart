import 'dart:io';
import 'package:feature_cli/feature_cli.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory root;

  void write(String relative, String content) {
    final file = File(p.join(root.path, relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  Doctor doctor({Set<String> tools = const {}, String platform = 'linux'}) =>
      Doctor(
        repoRoot: root.path,
        hasTool: tools.contains,
        platform: platform,
        home: p.join(root.path, 'home'),
      );

  Iterable<String> messages(List<DoctorFinding> findings, DoctorLevel level) =>
      findings.where((f) => f.level == level).map((f) => f.message);

  setUp(() => root = Directory.systemTemp.createTempSync('doctor_test_'));
  tearDown(() => root.deleteSync(recursive: true));

  group('toolchain', () {
    setUp(() => write('apps/main_app/.fvmrc', '{"flutter": "3.47.8"}'));

    test('errors when fvm is missing', () {
      final findings = doctor().run();
      expect(messages(findings, DoctorLevel.error),
          contains(contains('fvm is not installed')));
    });

    test('warns when the pinned Flutter SDK is not linked', () {
      final findings = doctor(tools: {'fvm'}).run();
      expect(messages(findings, DoctorLevel.warning),
          contains(contains('3.47.8 is not linked')));
    });

    test('is ok when fvm and the SDK link exist', () {
      Directory(p.join(root.path, 'apps/main_app/.fvm/flutter_sdk'))
          .createSync(recursive: true);
      final findings = doctor(tools: {'fvm'}).run();
      expect(messages(findings, DoctorLevel.ok), contains(contains('3.47.8')));
      expect(Doctor.hasErrors(findings), isFalse);
    });

    test('requires flutterfire on macOS when the iOS project uses it', () {
      write('apps/main_app/ios/Runner.xcodeproj/project.pbxproj',
          'flutterfire bundle-service-file');
      expect(
        messages(doctor(tools: {'fvm', 'pod'}, platform: 'macos').run(),
            DoctorLevel.error),
        contains(contains('flutterfire CLI is missing')),
      );
      expect(
        Doctor.hasErrors(
            doctor(tools: {'fvm', 'pod', 'flutterfire'}, platform: 'macos')
                .run()),
        isFalse,
      );
    });

    test('finds flutterfire in the pub cache even when it is not on PATH', () {
      write(
          'apps/main_app/ios/Runner.xcodeproj/project.pbxproj', 'flutterfire');
      write('home/.pub-cache/bin/flutterfire', '');
      final findings = doctor(tools: {'fvm', 'pod'}, platform: 'macos').run();
      expect(Doctor.hasErrors(findings), isFalse);
    });

    test('does not require flutterfire off macOS', () {
      write(
          'apps/main_app/ios/Runner.xcodeproj/project.pbxproj', 'flutterfire');
      expect(Doctor.hasErrors(doctor(tools: {'fvm'}).run()), isFalse);
    });
  });

  group('generated code', () {
    void injectablePackage({required bool withConfig}) {
      write('packages/features/demo/pubspec.yaml',
          'name: demo\ndev_dependencies:\n  injectable_generator: ^2.6.0\n');
      write('packages/features/demo/lib/src/di/injection.dart',
          '@InjectableInit()\nvoid init() {}\n');
      if (withConfig)
        write('packages/features/demo/lib/src/di/injection.config.dart',
            '// generated');
    }

    test('errors when the generated config is missing', () {
      injectablePackage(withConfig: false);
      final findings = doctor().run();
      expect(messages(findings, DoctorLevel.error),
          contains(contains('packages/features/demo')));
    });

    test('errors when an annotated class is not in the generated config', () {
      injectablePackage(withConfig: true);
      write('packages/features/demo/lib/src/data/repo.dart',
          '@LazySingleton(as: Repo)\nclass RepoImpl implements Repo {}\n');
      final findings = doctor().run();
      expect(messages(findings, DoctorLevel.error),
          contains(contains('does not register RepoImpl')));
    });

    test('errors when the generated config imports files that no longer exist',
        () {
      injectablePackage(withConfig: false);
      write('packages/features/demo/lib/src/di/injection.config.dart',
          "import '../data/removed_datasource.dart' as _i1;\n");
      final findings = doctor().run();
      expect(messages(findings, DoctorLevel.error),
          contains(contains('imports files that no longer exist')));
    });

    test('is ok when every annotated class is registered', () {
      injectablePackage(withConfig: true);
      write('packages/features/demo/lib/src/data/repo.dart',
          '@injectable\nclass RepoImpl {}\n');
      write('packages/features/demo/lib/src/di/injection.config.dart',
          'gh.factory<RepoImpl>(() => RepoImpl());');
      final findings = doctor().run();
      expect(messages(findings, DoctorLevel.ok),
          contains(contains('Generated DI code present')));
    });
  });

  group('local files', () {
    test('errors when the imported firebase options are missing', () {
      write(
        'packages/core/core_api/lib/src/firebase/firebase_initializer.dart',
        "import 'firebase_options_development.dart';\nimport 'firebase_options_production.dart';\n",
      );
      write(
          'packages/core/core_api/lib/src/firebase/firebase_options_development.dart',
          '');
      final errors = messages(doctor().run(), DoctorLevel.error);
      expect(errors, contains(contains('firebase_options_production.dart')));
      expect(
          errors.join(), isNot(contains('firebase_options_development.dart')));
    });

    test('warns about flavors without a run config', () {
      write('packages/core/core_config/lib/src/app_env.dart',
          'enum Flavor {\n  development,\n  production,\n}\n');
      write('apps/main_app/configs/development.json', '{}');
      final warnings = messages(doctor().run(), DoctorLevel.warning);
      expect(warnings, contains(contains('production.json')));
      expect(warnings.join(), isNot(contains('development.json')));
    });
  });

  group('static token define', () {
    const apiFile = 'packages/features/demo/lib/src/config/demo_api.dart';
    const apiContent = '''import 'package:core_config/core_config.dart';
const demoApi = ApiServiceSpec(
  name: 'demo',
  auth: ApiAuthSpec.staticToken(token: String.fromEnvironment('DEMO_API_TOKEN')),
);
''';

    test('warns when static token define is missing from configs/<flavor>.json',
        () {
      write(apiFile, apiContent);
      write('apps/main_app/configs/development.json', '{}');
      final warnings = messages(doctor().run(), DoctorLevel.warning);
      expect(warnings, contains(contains('DEMO_API_TOKEN')));
      expect(warnings, contains(contains('demo')));
      expect(warnings, contains(contains('development.json')));
    });

    test('does not warn when static token define is present in configs', () {
      write(apiFile, apiContent);
      write('apps/main_app/configs/development.json',
          '{"DEMO_API_TOKEN": "my-secret-token"}');
      final warnings = messages(doctor().run(), DoctorLevel.warning);
      expect(warnings.join(), isNot(contains('DEMO_API_TOKEN')));
    });

    test('matches token define with double quotes', () {
      write(
        apiFile,
        'import \'package:core_config/core_config.dart\';\n'
        'const demoApi = ApiServiceSpec(\n'
        '  name: \'demo\',\n'
        '  auth: ApiAuthSpec.staticToken(token: String.fromEnvironment("DEMO_API_TOKEN")),\n'
        ');\n',
      );
      write('apps/main_app/configs/development.json', '{}');
      final warnings = messages(doctor().run(), DoctorLevel.warning);
      expect(warnings, contains(contains('DEMO_API_TOKEN')));
    });

    test('skips static token check when no flavor configs exist', () {
      write(apiFile, apiContent);
      // Only example.json exists or no configs directory
      write('apps/main_app/configs/example.json', '{}');
      final warnings = messages(doctor().run(), DoctorLevel.warning);
      expect(warnings.join(), isNot(contains('DEMO_API_TOKEN')));
    });
  });
}
