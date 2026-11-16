import 'dart:io';

import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory dir;
  late Repo repo;
  late SetupReport report;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('finish_setup_');
    repo = Repo(dir.path);
    report = SetupReport();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void withSdk() => Directory('${dir.path}/${FinishSetup.sdkPath}')
      .createSync(recursive: true);

  Future<void> run(FakeCommands commands, ScriptedPrompter prompter,
          {bool? runSetup}) =>
      FinishSetup(commands: commands, prompter: prompter, runSetup: runSetup)
          .run(repo, report);

  test('runs melos setup in the project when the SDK is there', () async {
    withSdk();
    final commands = FakeCommands();
    await run(commands, ScriptedPrompter([]));

    expect(commands.runs, [
      ['dart', 'run', 'melos', 'run', 'setup']
    ]);
    expect(commands.directories.single, dir.path);
    expect(report.changes.single, contains('Setup'));
  });

  test('installs the project SDK first with FVM', () async {
    final commands = FakeCommands();
    await run(commands, ScriptedPrompter([]));

    expect(commands.runs.first, ['fvm', 'install']);
    expect(commands.directories.first, endsWith('apps/main_app'));
    expect(commands.runs.last, ['dart', 'run', 'melos', 'run', 'setup']);
  });

  test('without FVM and without the SDK it explains instead of failing',
      () async {
    final commands = FakeCommands(installed: {'git'});
    await run(commands, ScriptedPrompter([]));

    expect(commands.runs, isEmpty);
    expect(report.warnings.single, contains('FVM is not installed'));
  });

  test('a failing step stops with the exact command to repeat', () async {
    final commands = FakeCommands(exitCodes: {'fvm': 1});
    await run(commands, ScriptedPrompter([]));
    expect(report.warnings.single, contains('fvm install failed'));
    expect(commands.runs.any((r) => r.contains('melos')), isFalse);

    withSdk();
    report = SetupReport();
    await run(FakeCommands(exitCodes: {'dart': 2}), ScriptedPrompter([]));
    expect(report.warnings.single, contains('dart run melos run setup'));
  });

  test('declining leaves the commands as next steps', () async {
    final commands = FakeCommands();
    await run(commands, ScriptedPrompter(['n']));

    expect(commands.runs, isEmpty);
    expect(report.nextSteps, hasLength(2));
    expect(report.nextSteps.last, contains('dart run melos run setup'));
  });

  test('the end of the input does not run the setup', () async {
    final commands = FakeCommands();
    await run(commands, ScriptedPrompter([], inputEnded: true));
    expect(commands.runs, isEmpty);
  });

  test('flags decide without a question', () async {
    withSdk();
    var commands = FakeCommands();
    var prompter = ScriptedPrompter([]);
    await run(commands, prompter, runSetup: true);
    expect(prompter.asked, isEmpty);
    expect(commands.runs, isNotEmpty);

    commands = FakeCommands();
    await run(commands, prompter, runSetup: false);
    expect(commands.runs, isEmpty);
  });
}
