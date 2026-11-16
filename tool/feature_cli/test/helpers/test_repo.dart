import 'dart:io';
import 'package:feature_cli/feature_cli.dart';
import 'package:path/path.dart' as p;

import 'mock_prompter.dart';

class TestRepo {
  TestRepo(this.rootDir);

  final Directory rootDir;

  String get path => rootDir.path;

  static TestRepo create() {
    final tempDir = Directory.systemTemp.createTempSync('feature_cli_test_');
    final repo = TestRepo(tempDir);
    repo._initStructure();
    return repo;
  }

  Prompter get defaultPrompter => MockPrompter(hasTerminal: false);

  FeatureScaffolder createScaffolder({
    Prompter? prompter,
    Set<String>? Function(String repoRoot)? iconLookup,
  }) =>
      FeatureScaffolder(
        repoRoot: path,
        prompter: prompter ?? defaultPrompter,
        iconLookup: iconLookup,
      );

  void dispose() {
    if (rootDir.existsSync()) {
      rootDir.deleteSync(recursive: true);
    }
  }

  static Directory _findRealTemplatesDir() {
    final candidate1 = Directory(p.join(Directory.current.path, 'templates'));
    if (candidate1.existsSync()) return candidate1;
    final candidate2 = Directory(
        p.join(Directory.current.path, 'tool', 'feature_cli', 'templates'));
    if (candidate2.existsSync()) return candidate2;

    var dir = Directory(p.dirname(Platform.script.toFilePath()));
    while (dir.path != dir.parent.path) {
      final cand =
          Directory(p.join(dir.path, 'tool', 'feature_cli', 'templates'));
      if (cand.existsSync()) return cand;
      final candLocal = Directory(p.join(dir.path, 'templates'));
      if (candLocal.existsSync() && dir.path.endsWith('feature_cli')) {
        return candLocal;
      }
      dir = dir.parent;
    }
    throw StateError(
        'Could not find templates directory from ${Directory.current.path}');
  }

  void _copyTemplates() {
    final sourceDir = _findRealTemplatesDir();
    final targetDir =
        Directory(p.join(rootDir.path, 'tool', 'feature_cli', 'templates'));
    for (final entity in sourceDir.listSync(recursive: true)) {
      if (entity is File) {
        final rel = p.relative(entity.path, from: sourceDir.path);
        final dest = File(p.join(targetDir.path, rel));
        dest.parent.createSync(recursive: true);
        dest.writeAsBytesSync(entity.readAsBytesSync());
      }
    }
  }

  void _initStructure() {
    _copyTemplates();

    // 1. melos.yaml
    _writeFile('melos.yaml', '''name: superapp
packages:
  - apps/*
  - packages/**
''');

    // 2. apps/main_app/lib/app_modules.dart
    _writeFile('apps/main_app/lib/app_modules.dart',
        '''import 'package:auth/auth.dart';
import 'package:core_config/core_config.dart';
import 'package:home/home.dart';
// feature-registry:imports begin
// feature-registry:imports end

List<FeatureModule> buildAppModules() {
  return [
    AuthModule(),
    HomeModule(),
    // feature-registry:modules begin
    // feature-registry:modules end
  ];
}
''');

    // 3. apps/main_app/pubspec.yaml
    _writeFile('apps/main_app/pubspec.yaml', '''name: superapp
dependencies:
  flutter:
    sdk: flutter
  auth:
    path: ../../packages/features/auth
  home:
    path: ../../packages/features/home
  # feature-registry:deps begin
  # feature-registry:deps end
''');

    // 4. packages/dev/demo_mode/lib/src/demo_modules.dart
    _writeFile('packages/dev/demo_mode/lib/src/demo_modules.dart',
        '''import 'package:demo_mode/src/core/demo_module.dart';
// feature-registry:demo-imports begin
import 'package:demo_mode/src/modules/auth/auth_demo_module.dart';
// feature-registry:demo-imports end

final List<DemoModule> demoModules = <DemoModule>[
  // feature-registry:demo-modules begin
  AuthDemoModule(),
  // feature-registry:demo-modules end
];
''');

    // 5. packages/dev/demo_mode/pubspec.yaml
    _writeFile('packages/dev/demo_mode/pubspec.yaml', '''name: demo_mode
dependencies:
  flutter:
    sdk: flutter
  auth:
    path: ../../features/auth
  core_api:
    path: ../../core/core_api
  # feature-registry:deps begin
  # feature-registry:deps end
''');

    // 6. packages/features/auth (minimal marker file)
    _writeFile('packages/features/auth/pubspec.yaml', '''name: auth
''');

    // 7. packages/core/core_config/lib/src/app_env.dart
    _writeFile(
        'packages/core/core_config/lib/src/app_env.dart', '''enum Flavor {
  development,
  production,
}
''');
  }

  void _writeFile(String relativePath, String content) {
    final file = File(p.join(rootDir.path, relativePath));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  String readFile(String relativePath) {
    return File(p.join(rootDir.path, relativePath)).readAsStringSync();
  }

  void writeFile(String relativePath, String content) {
    _writeFile(relativePath, content);
  }

  void writeBytes(String relativePath, List<int> bytes) {
    final file = File(p.join(rootDir.path, relativePath));
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  }

  bool fileExists(String relativePath) {
    return File(p.join(rootDir.path, relativePath)).existsSync();
  }

  bool dirExists(String relativePath) {
    return Directory(p.join(rootDir.path, relativePath)).existsSync();
  }

  Map<String, List<int>> takeSnapshot() {
    final map = <String, List<int>>{};
    for (final entity in rootDir.listSync(recursive: true)) {
      if (entity is File) {
        final rel =
            p.relative(entity.path, from: rootDir.path).replaceAll('\\', '/');
        map[rel] = entity.readAsBytesSync();
      }
    }
    return map;
  }
}
