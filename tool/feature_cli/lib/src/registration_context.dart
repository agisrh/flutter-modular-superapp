import 'dart:io';
import 'package:path/path.dart' as p;

import 'markers.dart';
import 'registration.dart';

class RegistrationContext {
  RegistrationContext({
    required this.appModulesFile,
    required this.mainAppPubspecFile,
    required this.demoModulesFile,
    required this.demoModePubspecFile,
    required this.appModulesContent,
    required this.mainAppPubspecContent,
    required this.demoModulesContent,
    required this.demoModePubspecContent,
  });

  final File appModulesFile;
  final File mainAppPubspecFile;
  final File demoModulesFile;
  final File demoModePubspecFile;
  final String appModulesContent;
  final String mainAppPubspecContent;
  final String demoModulesContent;
  final String demoModePubspecContent;

  static RegistrationContext? loadAndValidate({
    required String repoRoot,
    required String appModulesPath,
    required String mainAppPubspecPath,
    required String demoModulesPath,
    required String demoModePubspecPath,
    required bool seed,
    required void Function(String error) onError,
  }) {
    final appModulesFile = File(appModulesPath);
    final mainAppPubspecFile = File(mainAppPubspecPath);
    final demoModulesFile = File(demoModulesPath);
    final demoModePubspecFile = File(demoModePubspecPath);

    if (!appModulesFile.existsSync()) {
      onError('File not found: ${p.relative(appModulesPath, from: repoRoot)}.');
      return null;
    }
    if (!mainAppPubspecFile.existsSync()) {
      onError(
          'File not found: ${p.relative(mainAppPubspecPath, from: repoRoot)}.');
      return null;
    }
    if (!demoModulesFile.existsSync()) {
      onError(
          'File not found: ${p.relative(demoModulesPath, from: repoRoot)}.');
      return null;
    }
    if (seed && !demoModePubspecFile.existsSync()) {
      onError(
          'File not found: ${p.relative(demoModePubspecPath, from: repoRoot)}.');
      return null;
    }

    final appModulesContent = appModulesFile.readAsStringSync();
    final mainAppPubspecContent = mainAppPubspecFile.readAsStringSync();
    final demoModulesContent = demoModulesFile.readAsStringSync();
    final demoModePubspecContent = demoModePubspecFile.existsSync()
        ? demoModePubspecFile.readAsStringSync()
        : '';

    try {
      FeatureRegistration.validateMarkers(
        appModulesContent: appModulesContent,
        mainAppPubspecContent: mainAppPubspecContent,
        demoModulesContent: demoModulesContent,
        demoModePubspecContent: demoModePubspecContent,
        seed: seed,
        appModulesPath: appModulesPath,
        mainAppPubspecPath: mainAppPubspecPath,
        demoModulesPath: demoModulesPath,
        demoModePubspecPath: demoModePubspecPath,
      );
    } on MarkerException catch (e) {
      onError(e.message);
      return null;
    }

    return RegistrationContext(
      appModulesFile: appModulesFile,
      mainAppPubspecFile: mainAppPubspecFile,
      demoModulesFile: demoModulesFile,
      demoModePubspecFile: demoModePubspecFile,
      appModulesContent: appModulesContent,
      mainAppPubspecContent: mainAppPubspecContent,
      demoModulesContent: demoModulesContent,
      demoModePubspecContent: demoModePubspecContent,
    );
  }
}
