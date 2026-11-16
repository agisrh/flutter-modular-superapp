import 'answers.dart';
import 'firebase_choice.dart';
import 'post_actions.dart';
import 'prompter.dart';
import 'questions.dart';
import 'usage.dart';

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
    Map<String, String>? firebaseProjects,
    this.runFlutterfire = false,
    this.androidId,
    this.iosId,
    this.license,
    this.licenseHolder,
    this.post = const PostActions(),
    this.useDefaults = false,
    this.force = false,
    this.plain = false,
    this.repoRoot,
  })  : baseUrls = baseUrls ?? {},
        firebaseProjects = firebaseProjects ?? {};

  final String? appName;
  final String? packageName;
  final String? orgId;
  final UiKit? uiKit;
  final EnvelopePreset? envelope;
  final LoginIdentifierKind? loginIdentifier;
  final FirebaseMode? firebase;
  final bool? demoMode;
  final Map<String, String> baseUrls;
  final Map<String, String> firebaseProjects;
  final bool runFlutterfire;
  final String? androidId;
  final String? iosId;
  final LicenseKind? license;
  final String? licenseHolder;
  final PostActions post;
  final bool useDefaults;
  final bool force;

  /// Plain lines even on a real terminal.
  final bool plain;
  final String? repoRoot;

  static const usage = optionsUsage;

  static SetupOptions parse(List<String> args) {
    String? value(int i, String flag) {
      if (i + 1 >= args.length) throw OptionsException('$flag needs a value.');
      return args[i + 1];
    }

    String? appName, packageName, orgId, root;
    UiKit? kit;
    EnvelopePreset? envelope;
    LoginIdentifierKind? loginIdentifier;
    FirebaseMode? firebase;
    bool? demo;
    var runFlutterfire = false;
    String? androidId, iosId, licenseHolder, gitRemote;
    LicenseKind? license;
    var freshGit = false;
    bool? runSetup;
    final firebaseProjects = <String, String>{};
    var defaults = false, force = false, plain = false;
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
          final next = i + 1 < args.length ? args[i + 1] : '';
          final named =
              FirebaseMode.values.where((m) => m.name == next).firstOrNull;
          if (named != null) i++;
          firebase = named ?? FirebaseMode.now;
        case '--no-firebase':
          firebase = FirebaseMode.none;
        case '--run-flutterfire':
          runFlutterfire = true;
        case '--android-id':
          androidId = value(i++, arg);
        case '--ios-id':
          iosId = value(i++, arg);
        case '--license':
          final v = value(i++, arg)!;
          license = LicenseKind.values.where((k) => k.name == v).firstOrNull ??
              (throw OptionsException(
                  '--license must be proprietary, mit, none or keep.'));
        case '--license-holder':
          licenseHolder = value(i++, arg);
        case '--git-remote':
          gitRemote = value(i++, arg);
        case '--fresh-git':
          freshGit = true;
        case '--run-setup':
          runSetup = true;
        case '--no-run-setup':
          runSetup = false;
        case '--demo-mode':
          demo = true;
        case '--no-demo-mode':
          demo = false;
        case '--defaults':
          defaults = true;
        case '--force':
          force = true;
        case '--plain':
          plain = true;
        default:
          if (arg.startsWith('--repo-root=')) {
            root = arg.substring('--repo-root='.length);
          } else if (arg.startsWith('--firebase-project-')) {
            final flavor = arg.substring('--firebase-project-'.length);
            if (!flavors.contains(flavor)) {
              throw OptionsException(
                  'Unknown flavor "$flavor". Valid flavors: ${flavors.join(', ')}.');
            }
            firebaseProjects[flavor] = value(i++, arg)!;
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
      firebaseProjects: firebaseProjects,
      runFlutterfire: runFlutterfire,
      androidId: androidId,
      iosId: iosId,
      license: license,
      licenseHolder: licenseHolder,
      post: PostActions(
          gitRemote: gitRemote, freshGit: freshGit, runSetup: runSetup),
      useDefaults: defaults,
      force: force,
      plain: plain,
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
    final android =
        androidId == null ? null : SetupAnswers.validateAndroidId(androidId!);
    final ios = iosId == null ? null : SetupAnswers.validateIosId(iosId!);
    for (final e in baseUrls.entries) {
      SetupAnswers.validateUrl(e.key, e.value);
    }

    final interactive = !useDefaults;
    String need(String? given, String flag, String question,
        {String? defaultValue,
        String? hint,
        required String Function(String) validate}) {
      if (given != null) return given;
      if (!interactive) {
        if (defaultValue != null) return defaultValue;
        throw OptionsException('$flag is required with --defaults.');
      }
      if (hint != null) prompter.note(hint);
      return prompter.ask(question,
          defaultValue: defaultValue, check: checking(validate));
    }

    if (interactive) prompter.heading('Your app');
    final appNameValue = SetupAnswers.validateAppName(need(
        name, '--app-name', 'App name',
        hint: Hints.appName, validate: SetupAnswers.validateAppName));
    final packageValue = SetupAnswers.validatePackage(
      need(package, '--package', 'Dart package name',
          defaultValue: Questions.slug(appNameValue),
          hint: Hints.package,
          validate: SetupAnswers.validatePackage),
    );
    final orgValue = SetupAnswers.validateOrg(need(
        org, '--org', 'Organization id (reverse domain)',
        defaultValue: 'com.example',
        hint: Hints.org,
        validate: SetupAnswers.validateOrg));
    final stores = android != null || ios != null || !interactive
        ? null
        : Questions.storeIds(
            prompter, '$orgValue.${packageValue.replaceAll('_', '')}');
    final kitValue =
        uiKit ?? (interactive ? Questions.kit(prompter) : UiKit.tecta);
    final urls =
        Questions.baseUrls(prompter, baseUrls, interactive: interactive);

    final login = loginIdentifier ??
        (interactive ? Questions.login(prompter) : LoginIdentifierKind.email);
    final choice = FirebaseChoice.resolve(prompter,
        interactive: interactive, mode: firebase, projects: firebaseProjects);

    final licenseValue = license ??
        (interactive ? Questions.license(prompter) : LicenseKind.proprietary);
    var holder = (licenseHolder ?? '').trim();
    if (holder.isEmpty &&
        licenseValue != LicenseKind.none &&
        licenseValue != LicenseKind.keep) {
      holder = interactive
          ? (() {
              prompter.note(Hints.holder);
              return prompter.ask('Copyright holder (company or person)',
                  defaultValue: appNameValue);
            })()
          : appNameValue;
    }
    return SetupAnswers(
      appName: appNameValue,
      packageName: packageValue,
      orgId: orgValue,
      uiKit: kitValue,
      envelope: envelope ?? EnvelopePreset.standard,
      loginIdentifier: login,
      firebase: choice.mode,
      demoMode: demoMode ?? (interactive ? Questions.demoMode(prompter) : true),
      baseUrls: urls,
      firebaseProjects: choice.projects,
      runFlutterfire: runFlutterfire,
      androidId: android ?? stores?.android,
      iosId: ios ?? stores?.ios,
      license: licenseValue,
      licenseHolder: holder,
    );
  }
}
