import 'dart:io';

import 'markers.dart';

class FeatureRegistration {
  static void validateMarkers({
    required String appModulesContent,
    required String mainAppPubspecContent,
    required String demoModulesContent,
    required String demoModePubspecContent,
    required bool seed,
    required String appModulesPath,
    required String mainAppPubspecPath,
    required String demoModulesPath,
    required String demoModePubspecPath,
  }) {
    MarkerEditor.validateMarkers(
      content: appModulesContent,
      beginMarker: MarkerEditor.appModulesImportsBegin,
      endMarker: MarkerEditor.appModulesImportsEnd,
      filePath: appModulesPath,
    );
    MarkerEditor.validateMarkers(
      content: appModulesContent,
      beginMarker: MarkerEditor.appModulesModulesBegin,
      endMarker: MarkerEditor.appModulesModulesEnd,
      filePath: appModulesPath,
    );
    MarkerEditor.validateMarkers(
      content: mainAppPubspecContent,
      beginMarker: MarkerEditor.mainAppDepsBegin,
      endMarker: MarkerEditor.mainAppDepsEnd,
      filePath: mainAppPubspecPath,
    );
    MarkerEditor.validateMarkers(
      content: demoModulesContent,
      beginMarker: MarkerEditor.demoModulesImportsBegin,
      endMarker: MarkerEditor.demoModulesImportsEnd,
      filePath: demoModulesPath,
    );
    MarkerEditor.validateMarkers(
      content: demoModulesContent,
      beginMarker: MarkerEditor.demoModulesModulesBegin,
      endMarker: MarkerEditor.demoModulesModulesEnd,
      filePath: demoModulesPath,
    );
    if (seed) {
      MarkerEditor.validateMarkers(
        content: demoModePubspecContent,
        beginMarker: MarkerEditor.demoModeDepsBegin,
        endMarker: MarkerEditor.demoModeDepsEnd,
        filePath: demoModePubspecPath,
      );
    }
  }

  static void register({
    required File appModulesFile,
    required File mainAppPubspecFile,
    required File demoModulesFile,
    required File demoModePubspecFile,
    required String name,
    required String pascalName,
    required bool seed,
    required String appModulesContent,
    required String mainAppPubspecContent,
    required String demoModulesContent,
    required String demoModePubspecContent,
  }) {
    var updatedAppModules = MarkerEditor.insertIntoBlock(
      content: appModulesContent,
      beginMarker: MarkerEditor.appModulesImportsBegin,
      endMarker: MarkerEditor.appModulesImportsEnd,
      susernameet: "import 'package:$name/$name.dart';",
      filePath: appModulesFile.path,
    );
    updatedAppModules = MarkerEditor.insertIntoBlock(
      content: updatedAppModules,
      beginMarker: MarkerEditor.appModulesModulesBegin,
      endMarker: MarkerEditor.appModulesModulesEnd,
      susernameet: '    ${pascalName}Module(),',
      filePath: appModulesFile.path,
    );
    appModulesFile.writeAsStringSync(updatedAppModules);

    final updatedMainPubspec = MarkerEditor.insertIntoBlock(
      content: mainAppPubspecContent,
      beginMarker: MarkerEditor.mainAppDepsBegin,
      endMarker: MarkerEditor.mainAppDepsEnd,
      susernameet: '  $name:\n    path: ../../packages/features/$name',
      identityCheck: RegExp(r'^\s*' + name + r':', multiLine: true),
      filePath: mainAppPubspecFile.path,
    );
    mainAppPubspecFile.writeAsStringSync(updatedMainPubspec);

    var updatedDemoModules = MarkerEditor.insertIntoBlock(
      content: demoModulesContent,
      beginMarker: MarkerEditor.demoModulesImportsBegin,
      endMarker: MarkerEditor.demoModulesImportsEnd,
      susernameet:
          "import 'package:demo_mode/src/modules/$name/${name}_demo_module.dart';",
      filePath: demoModulesFile.path,
    );
    updatedDemoModules = MarkerEditor.insertIntoBlock(
      content: updatedDemoModules,
      beginMarker: MarkerEditor.demoModulesModulesBegin,
      endMarker: MarkerEditor.demoModulesModulesEnd,
      susernameet: '  ${pascalName}DemoModule(),',
      filePath: demoModulesFile.path,
    );
    demoModulesFile.writeAsStringSync(updatedDemoModules);

    if (seed) {
      final updatedDemoPubspec = MarkerEditor.insertIntoBlock(
        content: demoModePubspecContent,
        beginMarker: MarkerEditor.demoModeDepsBegin,
        endMarker: MarkerEditor.demoModeDepsEnd,
        susernameet: '  $name:\n    path: ../../features/$name',
        identityCheck: RegExp(r'^\s*' + name + r':', multiLine: true),
        filePath: demoModePubspecFile.path,
      );
      demoModePubspecFile.writeAsStringSync(updatedDemoPubspec);
    }
  }

  static void unregister({
    required File appModulesFile,
    required File mainAppPubspecFile,
    required File demoModulesFile,
    required File demoModePubspecFile,
    required String name,
    required String pascalName,
  }) {
    if (appModulesFile.existsSync()) {
      var content = appModulesFile.readAsStringSync();
      content = MarkerEditor.removeFromBlock(
        content: content,
        beginMarker: MarkerEditor.appModulesImportsBegin,
        endMarker: MarkerEditor.appModulesImportsEnd,
        pattern: RegExp("import\\s+['\"]package:$name/$name\\.dart['\"];"),
        filePath: appModulesFile.path,
      );
      content = MarkerEditor.removeFromBlock(
        content: content,
        beginMarker: MarkerEditor.appModulesModulesBegin,
        endMarker: MarkerEditor.appModulesModulesEnd,
        pattern: RegExp('\\b${pascalName}Module\\s*\\(\\s*\\),?'),
        filePath: appModulesFile.path,
      );
      appModulesFile.writeAsStringSync(content);
    }

    if (mainAppPubspecFile.existsSync()) {
      var content = mainAppPubspecFile.readAsStringSync();
      content = MarkerEditor.removeYamlDependencyFromBlock(
        content: content,
        beginMarker: MarkerEditor.mainAppDepsBegin,
        endMarker: MarkerEditor.mainAppDepsEnd,
        packageName: name,
        filePath: mainAppPubspecFile.path,
      );
      mainAppPubspecFile.writeAsStringSync(content);
    }

    if (demoModulesFile.existsSync()) {
      var content = demoModulesFile.readAsStringSync();
      content = MarkerEditor.removeFromBlock(
        content: content,
        beginMarker: MarkerEditor.demoModulesImportsBegin,
        endMarker: MarkerEditor.demoModulesImportsEnd,
        pattern: RegExp(
            "import\\s+['\"]package:demo_mode/src/modules/$name/${name}_demo_module\\.dart['\"];"),
        filePath: demoModulesFile.path,
      );
      content = MarkerEditor.removeFromBlock(
        content: content,
        beginMarker: MarkerEditor.demoModulesModulesBegin,
        endMarker: MarkerEditor.demoModulesModulesEnd,
        pattern: RegExp('\\b${pascalName}DemoModule\\s*\\(\\s*\\),?'),
        filePath: demoModulesFile.path,
      );
      demoModulesFile.writeAsStringSync(content);
    }

    if (demoModePubspecFile.existsSync()) {
      var content = demoModePubspecFile.readAsStringSync();
      content = MarkerEditor.removeYamlDependencyFromBlock(
        content: content,
        beginMarker: MarkerEditor.demoModeDepsBegin,
        endMarker: MarkerEditor.demoModeDepsEnd,
        packageName: name,
        filePath: demoModePubspecFile.path,
      );
      demoModePubspecFile.writeAsStringSync(content);
    }
  }
}
