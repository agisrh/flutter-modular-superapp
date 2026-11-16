import 'dart:io';
import 'package:path/path.dart' as p;

import 'doctor_generated.dart';
import 'doctor_language.dart';
import 'doctor_local_files.dart';
import 'doctor_toolchain.dart';

enum DoctorLevel { ok, warning, error }

class DoctorFinding {
  const DoctorFinding(this.level, this.message, {this.fix});

  final DoctorLevel level;
  final String message;

  /// Command or step that resolves the finding.
  final String? fix;
}

/// Checks that a fresh clone is ready to build: toolchain, generated code and
/// the local files that are git-ignored.
class Doctor {
  Doctor({
    required this.repoRoot,
    bool Function(String tool)? hasTool,
    String? platform,
    String? home,
  })  : hasTool = hasTool ?? _onPath,
        platform = platform ?? Platform.operatingSystem,
        home = home ?? Platform.environment['HOME'] ?? '';

  final String repoRoot;
  final bool Function(String tool) hasTool;
  final String platform;
  final String home;

  List<DoctorFinding> run() => [
        ...checkToolchain(
          repoRoot: repoRoot,
          hasTool: hasTool,
          platform: platform,
          home: home,
        ),
        ...checkGeneratedCode(
          repoRoot: repoRoot,
          packageDirs: _packageDirs,
        ),
        ...checkLocalFiles(repoRoot: repoRoot),
        ...checkStaticTokens(repoRoot: repoRoot),
        ...checkLanguage(repoRoot: repoRoot),
      ];

  static bool hasErrors(List<DoctorFinding> findings) =>
      findings.any((f) => f.level == DoctorLevel.error);

  Iterable<Directory> _packageDirs() sync* {
    for (final top in ['apps', 'packages']) {
      final root = Directory(p.join(repoRoot, top));
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true, followLinks: false)) {
        if (entity is! Directory) continue;
        final rel = p.relative(entity.path, from: repoRoot).split(p.separator);
        if (rel.any((s) =>
            s.startsWith('.') ||
            s == 'build' ||
            s == 'ios' ||
            s == 'android')) {
          continue;
        }
        if (File(p.join(entity.path, 'pubspec.yaml')).existsSync()) {
          yield entity;
        }
      }
    }
  }

  static bool _onPath(String tool) {
    final result =
        Process.runSync(Platform.isWindows ? 'where' : 'which', [tool]);
    return result.exitCode == 0;
  }
}
