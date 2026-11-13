import 'dart:io';
import 'package:path/path.dart' as p;

import 'doctor.dart';

final _injectableAnnotation = RegExp(
  r'@(injectable|lazySingleton|singleton|Injectable|LazySingleton|Singleton|InjectableInit)\b',
);
final _injectableClass = RegExp(
  r'@(?:injectable|lazySingleton|singleton|Injectable|LazySingleton|Singleton)\b(?:\([^)]*\))?\s*(?:abstract\s+)?class\s+(\w+)',
);

List<DoctorFinding> checkGeneratedCode({
  required String repoRoot,
  required Iterable<Directory> Function() packageDirs,
}) {
  final findings = <DoctorFinding>[];
  var checked = 0;
  for (final dir in packageDirs()) {
    final pubspec = File(p.join(dir.path, 'pubspec.yaml'));
    if (!pubspec.readAsStringSync().contains('injectable_generator')) {
      continue;
    }
    final lib = Directory(p.join(dir.path, 'lib'));
    if (!lib.existsSync()) continue;

    File? initFile;
    final annotatedClasses = <String>{};
    for (final entity in lib.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith('.dart') ||
          entity.path.endsWith('.config.dart')) continue;
      final text = entity.readAsStringSync();
      if (!_injectableAnnotation.hasMatch(text)) continue;
      if (text.contains('@InjectableInit')) initFile = entity;
      for (final match in _injectableClass.allMatches(text)) {
        annotatedClasses.add(match.group(1)!);
      }
    }
    if (initFile == null) continue;

    checked++;
    final name = p.relative(dir.path, from: repoRoot);
    final config =
        File(p.join(p.dirname(initFile.path), 'injection.config.dart'));
    if (!config.existsSync()) {
      findings.add(DoctorFinding(
        DoctorLevel.error,
        '$name: generated injection.config.dart is missing.',
        fix: 'dart run melos run gen:all',
      ));
      continue;
    }
    final generated = config.readAsStringSync();
    final dangling = [
      for (final m
          in RegExp(r"import '(\.[^']+\.dart)'").allMatches(generated))
        if (!File(p.normalize(p.join(config.parent.path, m.group(1)!)))
            .existsSync())
          m.group(1)!,
    ];
    if (dangling.isNotEmpty) {
      findings.add(DoctorFinding(
        DoctorLevel.error,
        '$name: injection.config.dart is stale, it imports files that no longer exist (${dangling.first}).',
        fix:
            'delete .dart_tool/build and the config in that package, then dart run melos run gen:all',
      ));
      continue;
    }
    final unregistered = [
      for (final c in annotatedClasses)
        if (!RegExp('\\b$c\\b').hasMatch(generated)) c,
    ]..sort();
    if (unregistered.isNotEmpty) {
      findings.add(DoctorFinding(
        DoctorLevel.error,
        '$name: injection.config.dart is stale, it does not register ${unregistered.join(', ')}.',
        fix:
            'dart run melos run gen:all (if build_runner fails, delete .dart_tool/build in that package)',
      ));
    }
  }
  if (checked > 0 && !findings.any((f) => f.level != DoctorLevel.ok)) {
    findings.add(DoctorFinding(
        DoctorLevel.ok, 'Generated DI code present for $checked packages'));
  }
  return findings;
}
