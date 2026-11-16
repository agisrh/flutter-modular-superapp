import 'dart:io';

import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

class _Commands implements CommandRunner {
  _Commands({
    this.installed = const {'firebase', 'flutterfire'},
    this.loginOutput = 'Logged in as dev@acme.test',
    this.exitCode = 0,
  });

  final Set<String> installed;
  final String? loginOutput;
  final int exitCode;
  final runs = <List<String>>[];

  @override
  Future<bool> exists(String command) async => installed.contains(command);

  @override
  Future<String?> output(String command, List<String> args) async =>
      loginOutput;

  @override
  Future<int> run(String command, List<String> args,
      {String? workingDirectory}) async {
    runs.add([command, ...args]);
    return exitCode;
  }
}

class _Prompter implements Prompter {
  _Prompter(this.answers, {this.interactive = true});

  final List<String> answers;
  @override
  final bool interactive;
  final asked = <String>[];

  @override
  String ask(String message, {String? defaultValue}) {
    asked.add(message);
    return answers.isEmpty ? (defaultValue ?? '') : answers.removeAt(0);
  }
}

SetupAnswers _answers({
  FirebaseMode mode = FirebaseMode.now,
  Map<String, String> projects = const {
    'development': 'acme-dev',
    'staging': 'acme-stg',
    'production': 'acme-prod',
  },
  bool run = false,
}) =>
    SetupAnswers(
      appName: 'Acme Ops',
      packageName: 'acme_ops',
      orgId: 'com.acme',
      uiKit: UiKit.tecta,
      envelope: EnvelopePreset.standard,
      loginIdentifier: LoginIdentifierKind.username,
      firebase: mode,
      demoMode: true,
      baseUrls: const {
        'development': 'https://dev.acme.test',
        'staging': 'https://stg.acme.test',
        'production': 'https://api.acme.test',
      },
      firebaseProjects: projects,
      runFlutterfire: run,
    );

void main() {
  late Directory dir;
  late Repo repo;

  Future<SetupReport> configure(
    SetupAnswers answers,
    _Commands commands,
    _Prompter prompter,
  ) async {
    final report = SetupRunner(repo).run(answers, force: false);
    await FirebaseConfigurator(commands: commands, prompter: prompter)
        .run(repo, answers, report);
    return report;
  }

  String config(String flavor) =>
      repo.read('apps/main_app/configs/$flavor.json');

  setUp(() {
    dir = copyRepo();
    repo = Repo(dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('does nothing unless the mode is now', () async {
    final commands = _Commands();
    await configure(
        _answers(mode: FirebaseMode.later), commands, _Prompter([]));
    expect(commands.runs, isEmpty);
  });

  test('runs flutterfire once per flavor when allowed and turns Firebase on',
      () async {
    final commands = _Commands();
    final report =
        await configure(_answers(run: true), commands, _Prompter([]));

    expect(commands.runs, hasLength(3));
    expect(commands.runs.first.first, 'flutterfire');
    expect(
        commands.runs.first,
        containsAll([
          'configure',
          '--project=acme-dev',
          '--ios-bundle-id=com.acme.acmeops.dev',
          '--android-package-name=com.acme.acmeops.dev',
          '--yes',
        ]));
    expect(commands.runs.last, contains('--project=acme-prod'));
    expect(config('development'), contains('"FIREBASE_ENABLED": true'));
    expect(config('development'), contains('"CRASHLYTICS_ENABLED": false'));
    expect(config('production'), contains('"CRASHLYTICS_ENABLED": true'));
    expect(
        report.changes.where((c) => c.contains('is configured')), hasLength(3));
  });

  test('asks before each flavor and leaves the declined one for later',
      () async {
    final commands = _Commands();
    final prompter = _Prompter(['y', 'n', 'y']);
    final report = await configure(_answers(), commands, prompter);

    expect(prompter.asked, hasLength(3));
    expect(commands.runs, hasLength(2));
    expect(config('staging'), contains('"FIREBASE_ENABLED": false'));
    expect(config('production'), contains('"FIREBASE_ENABLED": true'));
    expect(
        report.nextSteps.any((s) => s.contains('--project=acme-stg')), isTrue);
  });

  test('an empty answer or the end of the input is not a yes', () async {
    final commands = _Commands();
    // The prompter falls back to each question's default, as it does at the end of the input.
    final prompter = _Prompter([]);
    await configure(_answers(), commands, prompter);

    expect(prompter.asked, hasLength(3));
    expect(prompter.asked.every((q) => q.contains('(y/N)')), isTrue);
    expect(commands.runs, isEmpty);
  });

  test('never runs flutterfire without --run-flutterfire when not interactive',
      () async {
    final commands = _Commands();
    final report = await configure(
        _answers(), commands, _Prompter([], interactive: false));

    expect(commands.runs, isEmpty);
    expect(report.nextSteps.any((s) => s.contains('flutterfire configure')),
        isTrue);
  });

  test('keeps the placeholders and explains what is missing', () async {
    for (final scenario in {
      'the Firebase CLI': _Commands(installed: {'flutterfire'}),
      'flutterfire': _Commands(installed: {'firebase'}),
      'signed in': _Commands(loginOutput: 'No authorized accounts'),
    }.entries) {
      final fresh = copyRepo();
      addTearDown(() => fresh.deleteSync(recursive: true));
      final answers = _answers(run: true);
      final report = SetupRunner(Repo(fresh.path)).run(answers, force: false);
      await FirebaseConfigurator(
          commands: scenario.value,
          prompter: _Prompter([])).run(Repo(fresh.path), answers, report);

      expect(scenario.value.runs, isEmpty, reason: scenario.key);
      expect(
          report.warnings.any((w) => w.contains('Firebase was not configured')),
          isTrue,
          reason: scenario.key);
      expect(Repo(fresh.path).read('apps/main_app/configs/development.json'),
          contains('"FIREBASE_ENABLED": false'));
    }
  });

  test('a failing flutterfire leaves the flavor unconfigured', () async {
    final commands = _Commands(exitCode: 1);
    final report =
        await configure(_answers(run: true), commands, _Prompter([]));

    expect(config('development'), contains('"FIREBASE_ENABLED": false'));
    expect(report.warnings.where((w) => w.contains('flutterfire failed')),
        hasLength(3));
  });

  test('without any project id everything is left as commands', () async {
    final commands = _Commands();
    final report = await configure(
        _answers(projects: const {}, run: true), commands, _Prompter([]));

    expect(commands.runs, isEmpty);
    expect(report.nextSteps.where((s) => s.contains('flutterfire configure')),
        hasLength(3));
  });
}
