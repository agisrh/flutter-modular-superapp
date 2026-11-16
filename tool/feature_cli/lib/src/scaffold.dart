import 'dart:io';
import 'package:path/path.dart' as p;

import 'api_config.dart';
import 'api_resolver.dart';
import 'file_ops.dart';
import 'icon_validator.dart';
import 'l10n_writer.dart';
import 'menu_config.dart';
import 'menu_resolver.dart';
import 'naming.dart';
import 'prompter.dart';
import 'registration_context.dart';
import 'remove_command.dart';
import 'templates.dart';

class FeatureCliResult {
  const FeatureCliResult({
    required this.success,
    required this.message,
    this.remainingReferences = const [],
  });

  final bool success;
  final String message;
  final List<String> remainingReferences;
}

class FeatureScaffolder {
  FeatureScaffolder({
    required this.repoRoot,
    this.prompter = const StdinPrompter(),
    this.iconLookup,
  });

  final String repoRoot;
  final Prompter prompter;
  final IconLookup? iconLookup;

  static const List<String> reservedPackages = [
    'main_app',
    'core_api',
    'core_config',
    'core_storage',
    'core_ui',
    'shared_models',
    'shared_test',
    'demo_mode',
    'auth',
    'home',
  ];

  String get appModulesPath =>
      p.join(repoRoot, 'apps', 'main_app', 'lib', 'app_modules.dart');
  String get mainAppPubspecPath =>
      p.join(repoRoot, 'apps', 'main_app', 'pubspec.yaml');
  String get demoModulesPath => p.join(repoRoot, 'packages', 'dev', 'demo_mode',
      'lib', 'src', 'demo_modules.dart');
  String get demoModePubspecPath =>
      p.join(repoRoot, 'packages', 'dev', 'demo_mode', 'pubspec.yaml');
  String featurePackageDir(String name) =>
      p.join(repoRoot, 'packages', 'features', name);

  int findNextDefaultOrder() => MenuResolver.findNextDefaultOrder(repoRoot);
  void validateMenuIdUnique(String featureName) =>
      MenuResolver.validateMenuIdUnique(repoRoot, featureName);

  FeatureCliResult add(
    String name, {
    bool seed = false,
    bool dryRun = false,
    bool noMenu = false,
    String? title,
    String? subtitle,
    String? description,
    String? icon,
    String? color,
    String? access,
    int? order,
    bool? apiHost,
    Map<String, String>? apiUrls,
    String? apiAuth,
    String? apiTokenDefine,
    String? apiHeader,
    String? apiPrefix,
    Prompter? prompter,
  }) {
    final activePrompter = prompter ?? this.prompter;
    FeatureNaming.validate(name);

    if (reservedPackages.contains(name)) {
      return FeatureCliResult(
        success: false,
        message: 'Cannot use reserved package name "$name".',
      );
    }

    final featureDir = Directory(featurePackageDir(name));
    if (featureDir.existsSync()) {
      return FeatureCliResult(
        success: false,
        message:
            'Feature "$name" already exists at ${p.relative(featureDir.path, from: repoRoot)}.',
      );
    }

    FeatureMenuConfig? menuConfig;
    FeatureApiConfig? apiConfig;
    String? headerWarning;
    try {
      // Step E.2: Validate all flags before any interactive prompt is shown
      if (!noMenu) {
        MenuResolver.validateMenuFlags(
          repoRoot: repoRoot,
          color: color,
          access: access,
          icon: icon,
          iconLookup: iconLookup,
        );
      }
      ApiResolver.validateApiFlags(
        repoRoot: repoRoot,
        name: name,
        apiHost: apiHost,
        apiUrls: apiUrls,
        apiAuth: apiAuth,
        apiTokenDefine: apiTokenDefine,
        apiHeader: apiHeader,
        apiPrefix: apiPrefix,
      );

      menuConfig = MenuResolver.resolve(
        repoRoot: repoRoot,
        name: name,
        noMenu: noMenu,
        title: title,
        subtitle: subtitle,
        description: description,
        icon: icon,
        color: color,
        access: access,
        order: order,
        prompter: activePrompter,
        iconLookup: iconLookup,
      );

      final apiResult = ApiResolver.resolve(
        repoRoot: repoRoot,
        name: name,
        apiHost: apiHost,
        apiUrls: apiUrls,
        apiAuth: apiAuth,
        apiTokenDefine: apiTokenDefine,
        apiHeader: apiHeader,
        apiPrefix: apiPrefix,
        prompter: activePrompter,
      );
      apiConfig = apiResult.apiConfig;
      headerWarning = apiResult.headerWarning;
    } on PrompterEofException catch (e) {
      return FeatureCliResult(success: false, message: e.message);
    } on ArgumentError catch (e) {
      return FeatureCliResult(
        success: false,
        message: e.message?.toString() ?? e.toString(),
      );
    }

    // Check registration markers and files
    String? regError;
    final regContext = RegistrationContext.loadAndValidate(
      repoRoot: repoRoot,
      appModulesPath: appModulesPath,
      mainAppPubspecPath: mainAppPubspecPath,
      demoModulesPath: demoModulesPath,
      demoModePubspecPath: demoModePubspecPath,
      seed: seed,
      onError: (err) => regError = err,
    );
    if (regContext == null) {
      return FeatureCliResult(success: false, message: regError!);
    }

    final pascalName = FeatureNaming.toPascalCase(name);
    final templates = FeatureTemplates.getTemplates(
      repoRoot: repoRoot,
      includeSeed: seed,
      includeApi: apiConfig != null,
    );

    if (dryRun) {
      final message = FileOps.formatDryRunAdd(
        name: name,
        pascalName: pascalName,
        templates: templates,
        repoRoot: repoRoot,
        appModulesPath: appModulesPath,
        mainAppPubspecPath: mainAppPubspecPath,
        demoModulesPath: demoModulesPath,
        demoModePubspecPath: demoModePubspecPath,
        seed: seed,
      );
      return FeatureCliResult(success: true, message: message);
    }

    final scaffoldError = FileOps.scaffoldAndRegister(
      repoRoot: repoRoot,
      name: name,
      pascalName: pascalName,
      seed: seed,
      templates: templates,
      variables: L10nWriter.buildTemplateVariables(
        name: name,
        menuConfig: menuConfig,
        apiConfig: apiConfig,
      ),
      regContext: regContext,
      featurePackageDir: featurePackageDir(name),
    );
    if (scaffoldError != null) {
      return FeatureCliResult(success: false, message: scaffoldError);
    }

    final buffer = StringBuffer('Feature "$name" added successfully.\n');
    if (menuConfig != null) {
      buffer.writeln(
        'Note: the English menu text is a copy of the text you entered; translate it in the en arb file.',
      );
    }
    if (headerWarning != null) {
      buffer.writeln(headerWarning);
    }
    buffer.writeln(
        'Next step: dart run melos bootstrap && dart run melos run gen:all');

    return FeatureCliResult(success: true, message: buffer.toString().trim());
  }

  FeatureCliResult remove(
    String name, {
    bool force = false,
    bool dryRun = false,
  }) =>
      RemoveCommand.execute(
        repoRoot: repoRoot,
        name: name,
        force: force,
        dryRun: dryRun,
      );
}
