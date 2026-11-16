import 'command_runner.dart';
import 'post_actions.dart';
import 'prompter.dart';
import 'repo.dart';
import 'steps/step.dart';

/// Disconnects the new project from the template repository.
///
/// A clone of the template still points `origin` at the template, so a push from the new project would go there. This
/// asks what to do, and never touches the history or the remote without an explicit yes (or the flag for it). It never
/// commits anything.
class GitSetup {
  const GitSetup(
      {required this.commands, required this.prompter, required this.actions});

  final CommandRunner commands;
  final Prompter prompter;
  final PostActions actions;

  static final _template =
      RegExp(r'flutter-(modular-superapp|monorepo-boilerplate)');

  Future<void> run(Repo repo, SetupReport report) async {
    if (!await commands.exists('git')) {
      report.warnings
          .add('Git is not installed, so the Git setup was skipped.');
      return;
    }
    final hasRepo = repo.exists('.git');
    final origin = hasRepo ? await _origin(repo) : null;
    final fromTemplate = origin != null && _template.hasMatch(origin);

    if (!hasRepo) {
      if (actions.freshGit || actions.gitRemote != null) {
        await _initialize(repo, report);
      } else {
        report.nextSteps
            .add('This folder is not a Git repository yet: git init -b main');
      }
      return;
    }
    if (!fromTemplate && !actions.freshGit) return;

    final fresh = actions.freshGit ||
        (actions.gitRemote == null &&
            prompter.interactive &&
            _askFresh(origin));
    if (fresh) {
      repo.delete('.git');
      await _initialize(repo, report);
      return;
    }
    await _repoint(repo, report, origin);
  }

  bool _askFresh(String? origin) {
    print(
        '\nThis folder is still connected to the template repository ($origin).');
    print('A push from here would send your code to the template.');
    return prompter.confirm(
        'Start a clean Git history for the new project? This deletes the template history (a new repository is created).',
        defaultYes: false);
  }

  Future<void> _initialize(Repo repo, SetupReport report) async {
    final code = await commands.run('git', ['init', '-b', 'main'],
        workingDirectory: repo.root);
    if (code != 0) {
      report.warnings.add(
          'git init failed (exit code $code); initialize the repository by hand.');
      return;
    }
    report.changes.add(
        'Git: started a new repository on the main branch. Nothing is committed yet.');
    final url = actions.gitRemote ??
        _askUrl('Remote URL of your new repository (empty = set it later)');
    if (url.isEmpty) {
      report.nextSteps
          .add('Connect your repository: git remote add origin <url>');
      return;
    }
    await _setRemote(repo, report, ['remote', 'add', 'origin', url], url);
  }

  Future<void> _repoint(Repo repo, SetupReport report, String? origin) async {
    final url = actions.gitRemote ??
        (prompter.interactive
            ? _askUrl(
                'URL of your own repository for origin (empty = remove the template remote)')
            : '');
    if (url.isEmpty && !prompter.interactive) {
      report.warnings.add(
          'origin still points at the template ($origin). Change it before you push: git remote set-url origin <your repository>');
      return;
    }
    if (url.isEmpty) {
      if (!prompter.confirm('Remove the template remote "origin"?',
          defaultYes: false)) {
        report.warnings.add(
            'origin still points at the template ($origin). Change it before you push.');
        return;
      }
      await _setRemote(repo, report, ['remote', 'remove', 'origin'], '');
      return;
    }
    await _setRemote(repo, report, ['remote', 'set-url', 'origin', url], url);
  }

  Future<void> _setRemote(
      Repo repo, SetupReport report, List<String> args, String url) async {
    final code = await commands.run('git', args, workingDirectory: repo.root);
    if (code != 0) {
      report.warnings.add('git ${args.join(' ')} failed (exit code $code).');
    } else {
      report.changes.add(url.isEmpty
          ? 'Git: removed the template remote.'
          : 'Git: origin now points at $url.');
    }
  }

  String _askUrl(String question) => prompter.interactive
      ? prompter.ask(question, defaultValue: '').trim()
      : '';

  Future<String?> _origin(Repo repo) async {
    final out = await commands
        .output('git', ['-C', repo.root, 'remote', 'get-url', 'origin']);
    return out?.trim();
  }
}
