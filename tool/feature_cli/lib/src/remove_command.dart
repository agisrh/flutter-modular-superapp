import 'dart:io';
import 'package:path/path.dart' as p;

import 'file_ops.dart';
import 'naming.dart';
import 'registration.dart';
import 'scaffold.dart';

class RemoveCommand {
  static FeatureCliResult execute({
    required String repoRoot,
    required String name,
    bool force = false,
    bool dryRun = false,
  }) {
    FeatureNaming.validate(name);

    if ((name == 'auth' || name == 'home') && !force) {
      return FeatureCliResult(
        success: false,
        message: 'Cannot remove core feature "$name" without --force.',
      );
    }

    final offendingFiles = findDependentFiles(repoRoot, name);
    if (offendingFiles.isNotEmpty) {
      final buffer = StringBuffer();
      buffer.writeln(
          'Cannot remove feature "$name" because other packages depend on or import it:');
      for (final f in offendingFiles) {
        buffer.writeln('  - ${p.relative(f, from: repoRoot)}');
      }
      return FeatureCliResult(
          success: false, message: buffer.toString().trim());
    }

    final featureDir =
        Directory(p.join(repoRoot, 'packages', 'features', name));
    final demoModDir = Directory(p.join(repoRoot, 'packages', 'dev',
        'demo_mode', 'lib', 'src', 'modules', name));
    final demoFixDir = Directory(p.join(
        repoRoot, 'packages', 'dev', 'demo_mode', 'fixtures', 'json', name));
    final demoTest = File(p.join(repoRoot, 'packages', 'dev', 'demo_mode',
        'test', 'handlers', '${name}_mock_handlers_test.dart'));

    final appModulesPath =
        p.join(repoRoot, 'apps', 'main_app', 'lib', 'app_modules.dart');
    final mainAppPubspecPath =
        p.join(repoRoot, 'apps', 'main_app', 'pubspec.yaml');
    final demoModulesPath = p.join(repoRoot, 'packages', 'dev', 'demo_mode',
        'lib', 'src', 'demo_modules.dart');
    final demoModePubspecPath =
        p.join(repoRoot, 'packages', 'dev', 'demo_mode', 'pubspec.yaml');

    final appModulesFile = File(appModulesPath);
    final mainAppPubspecFile = File(mainAppPubspecPath);
    final demoModulesFile = File(demoModulesPath);
    final demoModePubspecFile = File(demoModePubspecPath);

    if (dryRun) {
      final message = FileOps.formatDryRunRemove(
        name: name,
        repoRoot: repoRoot,
        featureDir: featureDir,
        demoModDir: demoModDir,
        demoFixDir: demoFixDir,
        demoTest: demoTest,
        appModulesPath: appModulesPath,
        mainAppPubspecPath: mainAppPubspecPath,
        demoModulesPath: demoModulesPath,
        demoModePubspecFile: demoModePubspecFile,
        demoModePubspecPath: demoModePubspecPath,
      );
      return FeatureCliResult(success: true, message: message);
    }

    // 1. Delete feature files
    if (featureDir.existsSync()) {
      featureDir.deleteSync(recursive: true);
    }
    if (demoModDir.existsSync()) {
      demoModDir.deleteSync(recursive: true);
    }
    if (demoFixDir.existsSync()) {
      demoFixDir.deleteSync(recursive: true);
    }
    if (demoTest.existsSync()) {
      demoTest.deleteSync();
    }
    final testHandlersDir = Directory(
        p.join(repoRoot, 'packages', 'dev', 'demo_mode', 'test', 'handlers'));
    if (testHandlersDir.existsSync()) {
      for (final entity in testHandlersDir.listSync()) {
        if (entity is File && p.basename(entity.path).startsWith('${name}_')) {
          entity.deleteSync();
        }
      }
    }

    final pascalName = FeatureNaming.toPascalCase(name);

    // 2-5. Unregister
    FeatureRegistration.unregister(
      appModulesFile: appModulesFile,
      mainAppPubspecFile: mainAppPubspecFile,
      demoModulesFile: demoModulesFile,
      demoModePubspecFile: demoModePubspecFile,
      name: name,
      pascalName: pascalName,
    );

    // 6. Check for dangling references
    final danglingCodeRefs = <String>[];
    final danglingDocRefs = <String>[];
    scanDanglingReferences(
      repoRoot: repoRoot,
      name: name,
      pascalName: pascalName,
      codeRefs: danglingCodeRefs,
      docRefs: danglingDocRefs,
    );

    final buffer = StringBuffer();
    buffer.writeln('Feature "$name" removed successfully.');
    buffer.writeln(
        'Run "dart run melos bootstrap" to update workspace dependencies.');

    if (danglingDocRefs.isNotEmpty) {
      buffer.writeln('Notice: remaining doc references (informational):');
      for (final ref in danglingDocRefs) {
        buffer.writeln('  - $ref');
      }
    }

    if (danglingCodeRefs.isNotEmpty) {
      buffer.writeln('Warning: remaining code references detected:');
      for (final ref in danglingCodeRefs) {
        buffer.writeln('  - $ref');
      }
      return FeatureCliResult(
        success: false,
        message: buffer.toString().trim(),
        remainingReferences: danglingCodeRefs,
      );
    }

    return FeatureCliResult(success: true, message: buffer.toString().trim());
  }

  static List<String> findDependentFiles(String repoRoot, String featureName) {
    final offending = <String>[];
    final packagesDir = Directory(p.join(repoRoot, 'packages'));
    if (!packagesDir.existsSync()) return offending;

    for (final entity in packagesDir.listSync(recursive: true)) {
      if (entity is! File) continue;
      final path = entity.path.replaceAll('\\', '/');

      // Skip the feature package itself
      if (path.contains('/packages/features/$featureName/')) continue;
      // Skip demo_mode (handled during remove)
      if (path.contains('/packages/dev/demo_mode/')) continue;

      if (path.endsWith('pubspec.yaml')) {
        final content = entity.readAsStringSync();
        if (RegExp(r'^\s*' + featureName + r'\s*:', multiLine: true)
            .hasMatch(content)) {
          offending.add(entity.path);
        }
      } else if (path.endsWith('.dart')) {
        final content = entity.readAsStringSync();
        if (content.contains('package:$featureName/')) {
          offending.add(entity.path);
        }
      }
    }
    return offending;
  }

  static void scanDanglingReferences({
    required String repoRoot,
    required String name,
    required String pascalName,
    required List<String> codeRefs,
    required List<String> docRefs,
  }) {
    final searchDirs = ['apps', 'packages', 'docs'];
    final patterns = [
      'package:$name/',
      '${pascalName}Module',
      '${pascalName}DemoModule',
    ];
    const textExtensions = {'.dart', '.yaml', '.md', '.json', '.arb'};

    for (final dirName in searchDirs) {
      final dir = Directory(p.join(repoRoot, dirName));
      if (!dir.existsSync()) continue;

      for (final entity in dir.listSync(recursive: true)) {
        if (entity is! File) continue;
        final rel =
            p.relative(entity.path, from: repoRoot).replaceAll('\\', '/');

        if (rel.startsWith('docs/tasks/')) continue;

        final segments = rel.split('/');
        if (segments.any((seg) =>
            seg.startsWith('.') ||
            seg == 'build' ||
            seg == 'ios' ||
            seg == 'android')) {
          continue;
        }

        final ext = p.extension(rel).toLowerCase();
        if (!textExtensions.contains(ext)) continue;

        final content = entity.readAsStringSync();
        var matched = false;

        for (final pat in patterns) {
          if (content.contains(pat)) {
            matched = true;
            break;
          }
        }
        if (!matched && entity.path.endsWith('pubspec.yaml')) {
          if (RegExp(r'^\s*' + name + r'\s*:', multiLine: true)
              .hasMatch(content)) {
            matched = true;
          }
        }

        if (matched) {
          if (rel.startsWith('docs/')) {
            docRefs.add(rel);
          } else {
            codeRefs.add(rel);
          }
        }
      }
    }
  }
}
