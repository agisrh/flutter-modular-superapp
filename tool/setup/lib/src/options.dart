import 'answers.dart';
import 'prompter.dart';

class OptionsException implements Exception {
  const OptionsException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Command line flags of the wizard. Anything missing is asked interactively, or taken from the
/// defaults when `--defaults` is given.
class SetupOptions {
  SetupOptions({
    this.appName,
    this.packageName,
    this.orgId,
    this.uiKit,
    this.envelope,
    this.loginIdentifier,
    this.firebase,
    this.demoMode,
    Map<String, String>? baseUrls,
    this.useDefaults = false,
    this.force = false,
    this.repoRoot,
  }) : baseUrls = baseUrls ?? {};

  final String? appName;
  final String? packageName;
  final String? orgId;
  final UiKit? uiKit;
  final EnvelopePreset? envelope;
  final LoginIdentifierKind? loginIdentifier;
  final bool? firebase;
  final bool? demoMode;
  final Map<String, String> baseUrls;
  final bool useDefaults;
  final bool force;
  final String? repoRoot;

  static const defaultUrls = {
    'development': 'https://api-dev.example.test',
    'staging': 'https://api-stg.example.test',
    'production': 'https://api.example.test',
  };

  static const usage = '''
Usage: dart run tool/setup/bin/setup.dart [options]

  --app-name <text>        Display name of the app
  --package <name>         Dart package name (lower snake_case); default derived from the app name
  --org <reverse.domain>   Organization id, for example com.acme (application id = org + package)
  --ui-kit <tecta|material>   Default: tecta
  --firebase / --no-firebase  Use Firebase (default: no; no removes the core_firebase package)
  --login-identifier <email|username>  What users type to sign in (default: email)
  --envelope <standard|raw>   API response format (default: standard)
  --demo-mode / --no-demo-mode  Demo mode in the development flavor (default: on)
  --base-url-development <url>, --base-url-staging <url>, --base-url-production <url>
  --defaults               Do not ask; use the defaults for everything not given
  --force                  Run even if the clone is already customized
  --repo-root=<path>       Repository root (default: the current repository)
''';

  static SetupOptions parse(List<String> args) {
    String? value(int i, String flag) {
      if (i + 1 >= args.length) throw OptionsException('$flag needs a value.');
      return args[i + 1];
    }

    String? appName, packageName, orgId, root;
    UiKit? kit;
    EnvelopePreset? envelope;
    LoginIdentifierKind? loginIdentifier;
    bool? firebase, demo;
    var defaults = false, force = false;
    final urls = <String, String>{};

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      switch (arg) {
        case '--app-name':
          appName = value(i++, arg);
        case '--package':
          packageName = value(i++, arg);
        case '--org':
          orgId = value(i++, arg);
        case '--ui-kit':
          final v = value(i++, arg)!;
          kit = UiKit.values.where((k) => k.name == v).firstOrNull ??
              (throw OptionsException('--ui-kit must be tecta or material.'));
        case '--login-identifier':
          final v = value(i++, arg)!;
          loginIdentifier = LoginIdentifierKind.values
                  .where((k) => k.name == v)
                  .firstOrNull ??
              (throw OptionsException(
                  '--login-identifier must be email or username.'));
        case '--envelope':
          final v = value(i++, arg)!;
          envelope = EnvelopePreset.values
                  .where((e) => e.name == v)
                  .firstOrNull ??
              (throw OptionsException('--envelope must be standard or raw.'));
        case '--firebase':
          firebase = true;
        case '--no-firebase':
          firebase = false;
        case '--demo-mode':
          demo = true;
        case '--no-demo-mode':
          demo = false;
        case '--defaults':
          defaults = true;
        case '--force':
          force = true;
        default:
          if (arg.startsWith('--repo-root=')) {
            root = arg.substring('--repo-root='.length);
          } else if (arg.startsWith('--base-url-')) {
            final flavor = arg.substring('--base-url-'.length);
            if (!flavors.contains(flavor))
              throw OptionsException(
                  'Unknown flavor "$flavor". Valid flavors: ${flavors.join(', ')}.');
            urls[flavor] = value(i++, arg)!;
          } else {
            throw OptionsException('Unknown option "$arg".\n$usage');
          }
      }
    }
    return SetupOptions(
      appName: appName,
      packageName: packageName,
      orgId: orgId,
      uiKit: kit,
      envelope: envelope,
      loginIdentifier: loginIdentifier,
      firebase: firebase,
      demoMode: demo,
      baseUrls: urls,
      useDefaults: defaults,
      force: force,
      repoRoot: root,
    );
  }

  /// Validates the flags, then asks (or defaults) the rest. Everything is validated before any question.
  SetupAnswers resolve(Prompter prompter) {
    final name =
        appName == null ? null : SetupAnswers.validateAppName(appName!);
    final package =
        packageName == null ? null : SetupAnswers.validatePackage(packageName!);
    final org = orgId == null ? null : SetupAnswers.validateOrg(orgId!);
    for (final e in baseUrls.entries) {
      SetupAnswers.validateUrl(e.key, e.value);
    }

    final interactive = !useDefaults;
    String need(String? given, String flag, String question,
        {String? defaultValue}) {
      if (given != null) return given;
      if (!interactive) {
        if (defaultValue != null) return defaultValue;
        throw OptionsException('$flag is required with --defaults.');
      }
      return prompter.ask(question, defaultValue: defaultValue);
    }

    final appNameValue = SetupAnswers.validateAppName(
        need(name, '--app-name', 'App name (display name)'));
    final packageValue = SetupAnswers.validatePackage(
      need(package, '--package', 'Dart package name',
          defaultValue: _slug(appNameValue)),
    );
    final orgValue = SetupAnswers.validateOrg(need(
        org, '--org', 'Organization id (reverse domain)',
        defaultValue: 'com.example'));
    final kitValue = uiKit ?? (interactive ? _askKit(prompter) : UiKit.tecta);
    final urls = {
      for (final f in flavors)
        f: SetupAnswers.validateUrl(
          f,
          baseUrls[f] ??
              (interactive
                  ? prompter.ask('Base URL for $f',
                      defaultValue: defaultUrls[f])
                  : defaultUrls[f]!),
        ),
    };

    return SetupAnswers(
      appName: appNameValue,
      packageName: packageValue,
      orgId: orgValue,
      uiKit: kitValue,
      envelope: envelope ?? EnvelopePreset.standard,
      loginIdentifier: loginIdentifier ??
          (interactive ? _askLogin(prompter) : LoginIdentifierKind.email),
      firebase: firebase ??
          (interactive
              ? _askYesNo(prompter,
                  'Use Firebase (push notifications and Crashlytics)?', false)
              : false),
      demoMode: demoMode ??
          (interactive
              ? _askYesNo(
                  prompter, 'Use demo mode in the development flavor?', true)
              : true),
      baseUrls: urls,
    );
  }

  static String _slug(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return RegExp(r'^[a-z]').hasMatch(slug) ? slug : 'app_$slug';
  }

  static LoginIdentifierKind _askLogin(Prompter prompter) {
    while (true) {
      final answer = prompter.ask('Users sign in with (email/username)',
          defaultValue: 'email');
      final kind = LoginIdentifierKind.values
          .where((k) => k.name == answer.toLowerCase())
          .firstOrNull;
      if (kind != null) return kind;
      print('Please answer email or username.');
    }
  }

  static UiKit _askKit(Prompter prompter) {
    while (true) {
      final answer =
          prompter.ask('UI kit (tecta/material)', defaultValue: 'tecta');
      final kit =
          UiKit.values.where((k) => k.name == answer.toLowerCase()).firstOrNull;
      if (kit != null) return kit;
      print('Please answer tecta or material.');
    }
  }

  static bool _askYesNo(Prompter prompter, String question, bool defaultValue) {
    final answer = prompter
        .ask('$question (y/n)', defaultValue: defaultValue ? 'y' : 'n')
        .toLowerCase();
    return answer == 'y' || answer == 'yes';
  }
}
