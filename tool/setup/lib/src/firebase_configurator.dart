import 'answers.dart';
import 'command_runner.dart';
import 'firebase_files.dart';
import 'prompter.dart';
import 'repo.dart';
import 'steps/step.dart';

/// Finishes `FirebaseMode.now`: checks the tools and the login, then runs `flutterfire configure` once per flavor.
///
/// Registering apps in a Firebase project changes something outside this repository, so every flavor is confirmed first
/// (unless `--run-flutterfire` was given). Whatever cannot run is left as an exact command in the report, and the
/// placeholder files keep the project building.
class FirebaseConfigurator {
  const FirebaseConfigurator({required this.commands, required this.prompter});

  final CommandRunner commands;
  final Prompter prompter;

  Future<void> run(Repo repo, SetupAnswers a, SetupReport report) async {
    if (a.firebase != FirebaseMode.now) return;

    final withProject = [
      for (final f in flavors)
        if ((a.firebaseProjects[f] ?? '').isNotEmpty) f,
    ];
    if (withProject.isEmpty) {
      return _manual(a, report, flavors, 'no Firebase project id was given');
    }
    final problem = await _toolsProblem();
    if (problem != null) return _manual(a, report, withProject, problem);

    final left = <String>[];
    for (final flavor in withProject) {
      final project = a.firebaseProjects[flavor]!;
      final android = a.androidIdFor(flavor);
      final ios = a.iosIdFor(flavor);
      final id = android == ios ? android : '$android (Android) and $ios (iOS)';
      final allowed = a.runFlutterfire ||
          (prompter.interactive &&
              _confirm('Register $id in the Firebase project "$project" now?'));
      if (!allowed) {
        left.add(flavor);
        continue;
      }
      final code = await commands.run(
          'flutterfire', FirebaseFiles.flutterfireArgs(a, flavor, project),
          workingDirectory: repo.root);
      if (code == 0) {
        _enable(repo, flavor);
        report.changes.add(
            'Firebase: $flavor is configured with the project "$project" (FIREBASE_ENABLED is true).');
      } else {
        left.add(flavor);
        report.warnings.add(
            'Firebase: flutterfire failed for $flavor (exit code $code). The placeholders stay and FIREBASE_ENABLED is false.');
      }
    }
    final unconfigured = [
      ...left,
      ...flavors.where((f) => !withProject.contains(f))
    ];
    if (unconfigured.isNotEmpty) {
      _manual(a, report, unconfigured, null);
    }
  }

  /// Null when flutterfire and the Firebase CLI are installed and signed in.
  Future<String?> _toolsProblem() async {
    if (!await commands.exists('firebase')) {
      return 'the Firebase CLI is not installed (npm install -g firebase-tools)';
    }
    if (!await commands.exists('flutterfire')) {
      return 'flutterfire is not installed (dart pub global activate flutterfire_cli)';
    }
    final accounts = await commands.output('firebase', ['login:list']);
    if (accounts == null || !accounts.contains('Logged in as')) {
      return 'you are not signed in to Firebase (run: firebase login)';
    }
    return null;
  }

  void _manual(SetupAnswers a, SetupReport report, List<String> forFlavors,
      String? reason) {
    if (reason != null) {
      report.warnings.add(
          'Firebase was not configured: $reason. The project builds with placeholders (FIREBASE_ENABLED is false).');
    }
    report.nextSteps.add(
        'Configure Firebase later: dart pub global activate flutterfire_cli, firebase login, then run for each flavor:');
    for (final flavor in forFlavors) {
      final project = a.firebaseProjects[flavor];
      report.nextSteps.add(
          '  ${FirebaseFiles.commandLine(a, flavor, project == null || project.isEmpty ? '<$flavor-firebase-project>' : project)}');
    }
    report.nextSteps.add(
        'Then set FIREBASE_ENABLED to true in apps/main_app/configs/<flavor>.json (CRASHLYTICS_ENABLED for production).');
  }

  void _enable(Repo repo, String flavor) {
    final pairs = [
      ('"FIREBASE_ENABLED": false', '"FIREBASE_ENABLED": true'),
      if (flavor == 'production')
        ('"CRASHLYTICS_ENABLED": false', '"CRASHLYTICS_ENABLED": true'),
    ];
    repo.replace('apps/main_app/configs/$flavor.json', pairs);
  }

  /// Registering apps changes something outside this repository, so only an explicit yes counts: an empty
  /// answer or the end of the input is a no.
  bool _confirm(String question) =>
      prompter.confirm(question, defaultYes: false);
}
