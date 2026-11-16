import 'command_runner.dart';
import 'prompter.dart';
import 'repo.dart';
import 'steps/step.dart';

/// Runs the first setup for the owner: installs the project's Flutter SDK, then `melos run setup` (dependencies, code
/// generation and doctor). It only writes inside this project and installs nothing global, so it is offered with a
/// default of yes; the end of the input is still never a yes.
class FinishSetup {
  const FinishSetup(
      {required this.commands, required this.prompter, this.runSetup});

  final CommandRunner commands;
  final Prompter prompter;

  /// Pre-answers the question (`--run-setup` and `--no-run-setup`); asked when null.
  final bool? runSetup;

  static const sdkPath = 'apps/main_app/.fvm/flutter_sdk';

  bool _offer() {
    prompter.heading('First setup');
    prompter.note(
        'The wizard can install the project Flutter SDK, fetch the dependencies, generate code and check your environment. It takes a few minutes.');
    return prompter.confirm('Run the first setup now?', defaultYes: true);
  }

  Future<void> run(Repo repo, SetupReport report) async {
    final go = runSetup ?? (prompter.interactive && _offer());
    if (!go) {
      report.nextSteps.insertAll(0, [
        'cd apps/main_app && fvm install   (once, installs the project Flutter SDK)',
        'dart run melos run setup   (dependencies, code generation and doctor)',
      ]);
      return;
    }
    if (!repo.exists(sdkPath)) {
      if (!await commands.exists('fvm')) {
        report.warnings.add(
            'FVM is not installed, so the setup was skipped. Run: dart pub global activate fvm, then cd apps/main_app && fvm install, then dart run melos run setup.');
        return;
      }
      final code = await commands.run('fvm', ['install'],
          workingDirectory: '${repo.root}/apps/main_app');
      if (code != 0) {
        report.warnings.add(
            'fvm install failed (exit code $code). Run it again in apps/main_app, then dart run melos run setup.');
        return;
      }
    }
    final code = await commands.run('dart', ['run', 'melos', 'run', 'setup'],
        workingDirectory: repo.root);
    if (code == 0) {
      report.changes.add(
          'Setup: dependencies installed, code generated and doctor checked.');
    } else {
      report.warnings.add(
          'The setup stopped (exit code $code). Read the messages above, fix them and run again: dart run melos run setup');
    }
  }
}
