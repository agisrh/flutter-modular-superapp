import 'dart:io';

import 'package:path/path.dart' as p;

import 'doctor.dart';

List<DoctorFinding> checkToolchain({
  required String repoRoot,
  required bool Function(String tool) hasTool,
  required String platform,
  required String home,
}) {
  final findings = <DoctorFinding>[];
  final main = p.join(repoRoot, 'apps', 'main_app');

  final fvmrc = File(p.join(main, '.fvmrc'));
  if (fvmrc.existsSync()) {
    final version = RegExp(r'"flutter"\s*:\s*"([^"]+)"')
        .firstMatch(fvmrc.readAsStringSync())
        ?.group(1);
    if (!hasTool('fvm')) {
      findings.add(
        const DoctorFinding(
          DoctorLevel.error,
          'fvm is not installed (the project pins its Flutter SDK with it).',
          fix: 'dart pub global activate fvm',
        ),
      );
    } else if (!Directory(p.join(main, '.fvm', 'flutter_sdk')).existsSync() &&
        !Link(p.join(main, '.fvm', 'flutter_sdk')).existsSync()) {
      findings.add(
        DoctorFinding(
          DoctorLevel.warning,
          'Flutter ${version ?? ''} is not linked for apps/main_app.',
          fix: 'cd apps/main_app && fvm install',
        ),
      );
    } else {
      findings.add(DoctorFinding(DoctorLevel.ok, 'Flutter ${version ?? ''} via fvm'));
    }
  }

  final pbxproj = File(p.join(main, 'ios', 'Runner.xcodeproj', 'project.pbxproj'));
  final needsFlutterfire =
      pbxproj.existsSync() && pbxproj.readAsStringSync().contains('flutterfire');
  if (needsFlutterfire && platform == 'macos') {
    final inPubCache = File(p.join(home, '.pub-cache', 'bin', 'flutterfire')).existsSync();
    if (hasTool('flutterfire') || inPubCache) {
      findings.add(
        const DoctorFinding(DoctorLevel.ok, 'flutterfire CLI (needed by the iOS build phases)'),
      );
    } else {
      findings.add(
        const DoctorFinding(
          DoctorLevel.error,
          'flutterfire CLI is missing: the iOS build fails with "flutterfire: command not found".',
          fix: 'dart pub global activate flutterfire_cli',
        ),
      );
    }
  }
  if (platform == 'macos' && Directory(p.join(main, 'ios')).existsSync() && !hasTool('pod')) {
    findings.add(
      const DoctorFinding(
        DoctorLevel.warning,
        'CocoaPods is not installed (needed for iOS builds).',
        fix: 'brew install cocoapods',
      ),
    );
  }
  return findings;
}
