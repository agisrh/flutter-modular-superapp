import 'dart:io';

import 'command_runner.dart';
import 'prompter.dart';
import 'repo.dart';
import 'steps/step.dart';

/// Runs the first setup for the owner: installs the project's Flutter SDK, then `melos run setup` (dependencies, code
/// generation and doctor). It only writes inside this project and installs nothing global, so it is offered with a
/// default of yes; the end of the input is still never a yes.
class FinishSetup {
  const FinishSetup(
      {required this.commands,
      required this.prompter,
      this.runSetup,
      this.isMacOS});

  final CommandRunner commands;
  final Prompter prompter;

  /// Pre-answers the question (`--run-setup` and `--no-run-setup`); asked when null.
  final bool? runSetup;

  /// Overrides the operating system, for tests.
  final bool? isMacOS;

  static const sdkPath = 'apps/main_app/.fvm/flutter_sdk';
  static const iosPath = 'apps/main_app/ios';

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
        if (_macOS(repo))
          'pod repo update   (macOS: the first iOS build needs a recent CocoaPods spec index)',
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
      await _updatePods(repo, report);
    } else {
      report.warnings.add(
          'The setup stopped (exit code $code). Read the messages above, fix them and run again: dart run melos run setup');
    }
  }

  bool _macOS(Repo repo) =>
      (isMacOS ?? Platform.isMacOS) && repo.exists(iosPath);

  /// CocoaPods needs a recent spec index to resolve the iOS dependencies; without it the first iOS build stops with
  /// "specs repository is too out-of-date". Refreshing it is local to this computer and can take a few minutes.
  Future<void> _updatePods(Repo repo, SetupReport report) async {
    if (!_macOS(repo) || !await commands.exists('pod')) return;
    final go = runSetup == true ||
        (prompter.interactive &&
            prompter.confirm(
                'Update the CocoaPods spec index now? The first iOS build needs a recent one; it can take a few minutes.',
                defaultYes: true));
    if (!go) {
      report.nextSteps.add(
          'pod repo update   (the first iOS build needs a recent CocoaPods spec index)');
      return;
    }
    final code = await commands.run('pod', ['repo', 'update'],
        workingDirectory: repo.root);
    if (code == 0) {
      report.changes.add('CocoaPods: spec index updated.');
    } else {
      report.warnings.add(
          'pod repo update failed (exit code $code). Run it again before the first iOS build; a flaky connection is the usual cause.');
    }
  }
}
