import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'doctor.dart';

List<DoctorFinding> checkLocalFiles({required String repoRoot}) {
  final findings = <DoctorFinding>[];

  final initializer = File(
    p.join(
      repoRoot,
      'packages',
      'core',
      'core_firebase',
      'lib',
      'src',
      'firebase_initializer.dart',
    ),
  );
  if (initializer.existsSync()) {
    final dir = initializer.parent.path;
    final imports = RegExp(r"'([^']*firebase_options_\w+\.dart)'")
        .allMatches(initializer.readAsStringSync());
    final missing = <String>[];
    for (final match in imports) {
      final file = p.basename(match.group(1)!);
      if (!File(p.join(dir, file)).existsSync()) missing.add(file);
    }
    if (missing.isNotEmpty) {
      findings.add(
        DoctorFinding(
          DoctorLevel.error,
          'Firebase options are missing (git-ignored): ${missing.join(', ')}.',
          fix: 'flutterfire configure --out=packages/core/core_firebase/lib/src/<file>',
        ),
      );
    }
  }

  final envFile = File(
    p.join(repoRoot, 'packages', 'core', 'core_config', 'lib', 'src', 'app_env.dart'),
  );
  if (envFile.existsSync()) {
    final enumBody =
        RegExp(r'enum Flavor \{([^}]*)\}').firstMatch(envFile.readAsStringSync())?.group(1) ?? '';
    final flavors = enumBody.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    final configs = p.join(repoRoot, 'apps', 'main_app', 'configs');
    final missing = [
      for (final f in flavors)
        if (!File(p.join(configs, '$f.json')).existsSync()) '$f.json',
    ];
    if (missing.isNotEmpty) {
      findings.add(
        DoctorFinding(
          DoctorLevel.warning,
          'No run config for: ${missing.join(', ')} (apps/main_app/configs).',
          fix: 'copy apps/main_app/configs/example.json and set FLAVOR, BASE_URL, LOCAL_STORAGE',
        ),
      );
    }
  }
  return findings;
}

List<DoctorFinding> checkStaticTokens({required String repoRoot}) {
  final findings = <DoctorFinding>[];
  final featuresDir = Directory(p.join(repoRoot, 'packages', 'features'));
  if (!featuresDir.existsSync()) return findings;

  final tokenDefines = <String, Set<String>>{};
  final tokenPattern = RegExp(r'''token:\s*String\.fromEnvironment\(["']([^"']+)["']\)''');

  for (final dir in featuresDir.listSync().whereType<Directory>()) {
    final featureName = p.basename(dir.path);
    final configDir = Directory(p.join(dir.path, 'lib', 'src', 'config'));
    if (!configDir.existsSync()) continue;

    for (final entity in configDir.listSync().whereType<File>()) {
      if (entity.path.endsWith('_api.dart')) {
        final content = entity.readAsStringSync();
        for (final match in tokenPattern.allMatches(content)) {
          final defineName = match.group(1);
          if (defineName != null && defineName.isNotEmpty) {
            tokenDefines.putIfAbsent(featureName, () => <String>{}).add(defineName);
          }
        }
      }
    }
  }

  if (tokenDefines.isEmpty) return findings;

  final configsDir = Directory(p.join(repoRoot, 'apps', 'main_app', 'configs'));
  if (!configsDir.existsSync()) return findings;

  final configFiles = configsDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json') && p.basename(f.path) != 'example.json')
      .toList();

  if (configFiles.isEmpty) return findings;

  for (final file in configFiles) {
    Map<String, dynamic> jsonContent;
    try {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map<String, dynamic>) {
        jsonContent = decoded;
      } else if (decoded is Map) {
        jsonContent = Map<String, dynamic>.from(decoded);
      } else {
        continue;
      }
    } catch (_) {
      continue;
    }

    for (final entry in tokenDefines.entries) {
      final feature = entry.key;
      for (final define in entry.value) {
        if (!jsonContent.containsKey(define)) {
          final relPath = p.relative(file.path, from: repoRoot);
          findings.add(
            DoctorFinding(
              DoctorLevel.warning,
              'Feature "$feature": define "$define" is missing in $relPath.',
              fix: 'add "$define": "<token>" to $relPath',
            ),
          );
        }
      }
    }
  }

  return findings;
}
