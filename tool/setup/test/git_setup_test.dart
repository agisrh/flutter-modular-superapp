import 'dart:io';

import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory dir;
  late Repo repo;
  late SetupReport report;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('git_setup_');
    repo = Repo(dir.path);
    report = SetupReport();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void makeRepo() => Directory('${dir.path}/.git').createSync();

  FakeCommands template() => FakeCommands(outputs: {
        'git -C ${dir.path} remote get-url origin':
            'git@github.com:agisrh/flutter-modular-superapp.git\n',
      });

  Future<void> run(FakeCommands commands, ScriptedPrompter prompter,
          [PostActions actions = const PostActions()]) =>
      GitSetup(commands: commands, prompter: prompter, actions: actions)
          .run(repo, report);

  test('does nothing in a repository that is not the template', () async {
    makeRepo();
    final commands = FakeCommands(outputs: {
      'git -C ${dir.path} remote get-url origin': 'git@github.com:acme/app.git',
    });
    await run(commands, ScriptedPrompter([]));
    expect(commands.runs, isEmpty);
  });

  test('git missing is a warning, not a failure', () async {
    makeRepo();
    await run(FakeCommands(installed: {}), ScriptedPrompter([]));
    expect(report.warnings.single, contains('Git is not installed'));
  });

  test('a folder that is not a repository gets a hint, or an init when asked',
      () async {
    await run(FakeCommands(), ScriptedPrompter([]));
    expect(report.nextSteps.single, contains('git init -b main'));

    final commands = FakeCommands();
    await run(
        commands,
        ScriptedPrompter([]),
        const PostActions(
            freshGit: true, gitRemote: 'git@github.com:acme/app.git'));
    expect(commands.runs, [
      ['git', 'init', '-b', 'main'],
      ['git', 'remote', 'add', 'origin', 'git@github.com:acme/app.git'],
    ]);
  });

  test('a clean history deletes the template history and starts a repository',
      () async {
    makeRepo();
    final commands = template();
    final prompter = ScriptedPrompter(['y', 'git@github.com:acme/app.git']);
    await run(commands, prompter);

    expect(repo.exists('.git'), isFalse);
    expect(commands.runs.first, ['git', 'init', '-b', 'main']);
    expect(commands.runs.last,
        ['git', 'remote', 'add', 'origin', 'git@github.com:acme/app.git']);
    expect(report.changes.any((c) => c.contains('Nothing is committed yet')),
        isTrue);
  });

  test('declining a clean history points origin at your repository', () async {
    makeRepo();
    final commands = template();
    await run(commands, ScriptedPrompter(['n', 'git@github.com:acme/app.git']));

    expect(repo.exists('.git'), isTrue);
    expect(commands.runs.single,
        ['git', 'remote', 'set-url', 'origin', 'git@github.com:acme/app.git']);
  });

  test('an empty URL removes the template remote only after a yes', () async {
    makeRepo();
    var commands = template();
    await run(commands, ScriptedPrompter(['n', '', 'y']));
    expect(commands.runs.single, ['git', 'remote', 'remove', 'origin']);

    commands = template();
    report = SetupReport();
    await run(commands, ScriptedPrompter(['n', '', 'n']));
    expect(commands.runs, isEmpty);
    expect(report.warnings.single, contains('still points at the template'));
  });

  test('the end of the input never deletes anything', () async {
    makeRepo();
    final commands = template();
    await run(commands, ScriptedPrompter([], inputEnded: true));

    expect(repo.exists('.git'), isTrue);
    expect(commands.runs.where((r) => r[1] == 'init' || r.contains('remove')),
        isEmpty);
  });

  test('not interactive without flags only warns', () async {
    makeRepo();
    final commands = template();
    await run(commands, ScriptedPrompter([], interactive: false));

    expect(commands.runs, isEmpty);
    expect(repo.exists('.git'), isTrue);
    expect(report.warnings.single, contains('git remote set-url origin'));
  });

  test('--git-remote sets origin without asking about the history', () async {
    makeRepo();
    final commands = template();
    final prompter = ScriptedPrompter([]);
    await run(commands, prompter,
        const PostActions(gitRemote: 'git@github.com:acme/app.git'));

    expect(prompter.asked, isEmpty);
    expect(commands.runs.single,
        ['git', 'remote', 'set-url', 'origin', 'git@github.com:acme/app.git']);
  });
}
