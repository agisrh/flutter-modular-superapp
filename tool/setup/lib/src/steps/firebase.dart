import '../answers.dart';
import '../firebase_files.dart';
import '../repo.dart';
import 'step.dart';

/// Sets up the Firebase files.
///
/// - `none` removes the `core_firebase` package and the lines that use it, plus the Android `google-services` Gradle
///   plugin and the iOS build phase that copies `GoogleService-Info.plist`.
/// - `later` and `now` keep everything and write git-ignored placeholder config files, so the project builds before
///   Firebase is configured. `now` is then finished by the Firebase configurator, which runs flutterfire.
class FirebaseStep implements SetupStep {
  const FirebaseStep();

  @override
  String get name => 'Firebase';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    switch (a.firebase) {
      case FirebaseMode.none:
        _removeFirebase(repo, a, report);
      case FirebaseMode.later:
        _writePlaceholders(repo, a, report);
        _explainLater(a, report);
      case FirebaseMode.now:
        _writePlaceholders(repo, a, report);
    }
  }

  void _writePlaceholders(Repo repo, SetupAnswers a, SetupReport report) {
    for (final flavor in flavors) {
      final id = a.applicationIdFor(flavor);
      repo.write(FirebaseFiles.androidConfig(flavor),
          FirebaseFiles.androidPlaceholder(id));
      repo.write(
          FirebaseFiles.iosConfig(flavor), FirebaseFiles.iosPlaceholder(id));
      repo.write(
          FirebaseFiles.dartOptions(flavor), FirebaseFiles.dartPlaceholder);
    }
    report.changes.add(
        'Firebase: kept the core_firebase package and wrote git-ignored placeholder files (no keys) so the project builds.');
  }

  void _explainLater(SetupAnswers a, SetupReport report) {
    report.changes
        .add('Firebase: not configured yet (FIREBASE_ENABLED is false).');
    report.nextSteps.add(
        'When your Firebase projects exist: dart pub global activate flutterfire_cli, firebase login, then run for each flavor:');
    for (final flavor in flavors) {
      report.nextSteps.add(
          '  ${FirebaseFiles.commandLine(a, flavor, '<$flavor-firebase-project>')}');
    }
    report.nextSteps.add(
        'Then set FIREBASE_ENABLED to true in apps/main_app/configs/<flavor>.json (CRASHLYTICS_ENABLED for production).');
  }

  static const package = 'packages/core/core_firebase';
  static const pubspec = 'apps/main_app/pubspec.yaml';
  static const injection = 'apps/main_app/lib/di/injection.dart';

  void _removeFirebase(Repo repo, SetupAnswers a, SetupReport report) {
    final unwired = _unwire(repo);
    if (!unwired) {
      report.warnings.add(
          'Firebase: the firebase: markers were not found in pubspec.yaml or injection.dart; remove core_firebase by hand.');
      return;
    }
    repo.delete(package);
    final native = [..._unwireAndroid(repo), ..._unwireIos(repo)];
    report.changes.add(
        'Firebase: removed the core_firebase package, the google-services Gradle plugin and the iOS GoogleService-Info.plist build phase.');
    for (final missing in native) {
      report.warnings.add(
          'Firebase: $missing was not found; remove it by hand if the native build asks for Firebase files.');
    }
    report.nextSteps.add(
        'Run dart run melos bootstrap again so the removed package is dropped from the workspace.');
  }

  static const gradleFiles = [
    'apps/main_app/android/app/build.gradle.kts',
    'apps/main_app/android/settings.gradle.kts',
  ];
  static const iosProject =
      'apps/main_app/ios/Runner.xcodeproj/project.pbxproj';
  static const iosPhase = 'Copy GoogleService-Info.plist to correct location';

  /// Removes the `com.google.gms.google-services` plugin line; returns what could not be found.
  List<String> _unwireAndroid(Repo repo) {
    final plugin = RegExp(
        r'^[ \t]*id\("com\.google\.gms\.google-services"\).*\n',
        multiLine: true);
    return [
      for (final file in gradleFiles)
        if (!_replace(repo, file, plugin, ''))
          'the google-services plugin in $file',
    ];
  }

  /// Removes the GoogleService-Info.plist build phase and its reference in the Runner target.
  List<String> _unwireIos(Repo repo) {
    if (!repo.exists(iosProject)) return ['the Xcode project'];
    final text = repo.read(iosProject);
    final id = RegExp(r'(\w{24}) /\* ' + RegExp.escape(iosPhase) + r' \*/,')
        .firstMatch(text)
        ?.group(1);
    if (id == null) return ['the "$iosPhase" build phase'];
    final reference = RegExp(
        r'^[ \t]*' + id + r' /\* ' + RegExp.escape(iosPhase) + r' \*/,\n',
        multiLine: true);
    final block = RegExp(
        r'^\t\t' +
            id +
            r' /\* ' +
            RegExp.escape(iosPhase) +
            r' \*/ = \{\n[\s\S]*?\n\t\t\};\n',
        multiLine: true);
    repo.write(
        iosProject, text.replaceFirst(reference, '').replaceFirst(block, ''));
    return const [];
  }

  bool _replace(Repo repo, String file, RegExp pattern, String replacement) {
    if (!repo.exists(file)) return false;
    final text = repo.read(file);
    if (!pattern.hasMatch(text)) return false;
    repo.write(file, text.replaceFirst(pattern, replacement));
    return true;
  }

  /// Removes the marked pubspec dependency and the marked init lines. Returns false when a marker is missing.
  bool _unwire(Repo repo) {
    if (!repo.exists(pubspec) || !repo.exists(injection)) return false;
    final deps = _stripBlock(repo.read(pubspec), 'firebase:deps');
    final init = _stripBlock(repo.read(injection), 'firebase:init');
    if (deps == null || init == null) return false;
    repo.write(pubspec, deps);
    repo.write(
      injection,
      init
          .split('\n')
          .where((l) => !l.contains('// firebase:import'))
          .join('\n'),
    );
    return true;
  }

  /// Drops the lines from `<name> begin` to `<name> end`, both included.
  String? _stripBlock(String text, String name) {
    final lines = text.split('\n');
    final begin = lines.indexWhere((l) => l.contains('$name begin'));
    final end = lines.indexWhere((l) => l.contains('$name end'));
    if (begin < 0 || end < begin) return null;
    return [...lines.take(begin), ...lines.skip(end + 1)].join('\n');
  }
}
