import 'dart:io';
import 'package:path/path.dart' as p;

import 'registration.dart';
import 'registration_context.dart';
import 'templates.dart';

class FileOps {
  static List<File> writeTemplates({
    required String repoRoot,
    required List<TemplateFile> templates,
    required String name,
    required String pascalName,
    required Map<String, String> variables,
  }) {
    final writtenFiles = <File>[];
    for (final tmpl in templates) {
      final destRel = tmpl.resolvePath(name, pascalName);
      final file = File(p.join(repoRoot, destRel));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        tmpl.render(name, pascalName, variables: variables),
      );
      writtenFiles.add(file);
    }
    return writtenFiles;
  }

  static void rollback({
    required List<File> writtenFiles,
    required String featurePackageDir,
    required File appModulesFile,
    required String appModulesContent,
    required File mainAppPubspecFile,
    required String mainAppPubspecContent,
    required File demoModulesFile,
    required String demoModulesContent,
    required File demoModePubspecFile,
    required String demoModePubspecContent,
    required bool seed,
  }) {
    for (final f in writtenFiles) {
      if (f.existsSync()) {
        f.deleteSync();
      }
    }
    final featureDir = Directory(featurePackageDir);
    if (featureDir.existsSync()) {
      featureDir.deleteSync(recursive: true);
    }
    appModulesFile.writeAsStringSync(appModulesContent);
    mainAppPubspecFile.writeAsStringSync(mainAppPubspecContent);
    demoModulesFile.writeAsStringSync(demoModulesContent);
    if (seed && demoModePubspecFile.existsSync()) {
      demoModePubspecFile.writeAsStringSync(demoModePubspecContent);
    }
  }

  static String? scaffoldAndRegister({
    required String repoRoot,
    required String name,
    required String pascalName,
    required bool seed,
    required List<TemplateFile> templates,
    required Map<String, String> variables,
    required RegistrationContext regContext,
    required String featurePackageDir,
  }) {
    final writtenFiles = <File>[];
    try {
      writtenFiles.addAll(
        writeTemplates(
          repoRoot: repoRoot,
          templates: templates,
          name: name,
          pascalName: pascalName,
          variables: variables,
        ),
      );

      FeatureRegistration.register(
        appModulesFile: regContext.appModulesFile,
        mainAppPubspecFile: regContext.mainAppPubspecFile,
        demoModulesFile: regContext.demoModulesFile,
        demoModePubspecFile: regContext.demoModePubspecFile,
        name: name,
        pascalName: pascalName,
        seed: seed,
        appModulesContent: regContext.appModulesContent,
        mainAppPubspecContent: regContext.mainAppPubspecContent,
        demoModulesContent: regContext.demoModulesContent,
        demoModePubspecContent: regContext.demoModePubspecContent,
      );
      return null;
    } catch (e) {
      rollback(
        writtenFiles: writtenFiles,
        featurePackageDir: featurePackageDir,
        appModulesFile: regContext.appModulesFile,
        appModulesContent: regContext.appModulesContent,
        mainAppPubspecFile: regContext.mainAppPubspecFile,
        mainAppPubspecContent: regContext.mainAppPubspecContent,
        demoModulesFile: regContext.demoModulesFile,
        demoModulesContent: regContext.demoModulesContent,
        demoModePubspecFile: regContext.demoModePubspecFile,
        demoModePubspecContent: regContext.demoModePubspecContent,
        seed: seed,
      );
      return 'Failed to scaffold feature "$name": $e';
    }
  }

  static String formatDryRunAdd({
    required String name,
    required String pascalName,
    required List<TemplateFile> templates,
    required String repoRoot,
    required String appModulesPath,
    required String mainAppPubspecPath,
    required String demoModulesPath,
    required String demoModePubspecPath,
    required bool seed,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('[dry-run] Would create files for feature "$name":');
    for (final tmpl in templates) {
      final destRel = tmpl.resolvePath(name, pascalName);
      buffer.writeln('  create: $destRel');
    }
    buffer.writeln('[dry-run] Would register in:');
    buffer.writeln('  ${p.relative(appModulesPath, from: repoRoot)}');
    buffer.writeln('  ${p.relative(mainAppPubspecPath, from: repoRoot)}');
    buffer.writeln('  ${p.relative(demoModulesPath, from: repoRoot)}');
    if (seed) {
      buffer.writeln('  ${p.relative(demoModePubspecPath, from: repoRoot)}');
    }
    return buffer.toString().trim();
  }

  static String formatDryRunRemove({
    required String name,
    required String repoRoot,
    required Directory featureDir,
    required Directory demoModDir,
    required Directory demoFixDir,
    required File demoTest,
    required String appModulesPath,
    required String mainAppPubspecPath,
    required String demoModulesPath,
    required File demoModePubspecFile,
    required String demoModePubspecPath,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('[dry-run] Would remove feature "$name":');
    if (featureDir.existsSync()) {
      buffer
          .writeln('  delete: ${p.relative(featureDir.path, from: repoRoot)}');
    }
    if (demoModDir.existsSync()) {
      buffer
          .writeln('  delete: ${p.relative(demoModDir.path, from: repoRoot)}');
    }
    if (demoFixDir.existsSync()) {
      buffer
          .writeln('  delete: ${p.relative(demoFixDir.path, from: repoRoot)}');
    }
    if (demoTest.existsSync()) {
      buffer.writeln('  delete: ${p.relative(demoTest.path, from: repoRoot)}');
    }
    buffer.writeln('[dry-run] Would unregister from:');
    buffer.writeln('  ${p.relative(appModulesPath, from: repoRoot)}');
    buffer.writeln('  ${p.relative(mainAppPubspecPath, from: repoRoot)}');
    buffer.writeln('  ${p.relative(demoModulesPath, from: repoRoot)}');
    if (demoModePubspecFile.existsSync()) {
      buffer.writeln('  ${p.relative(demoModePubspecPath, from: repoRoot)}');
    }
    return buffer.toString().trim();
  }
}
