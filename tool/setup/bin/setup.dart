import 'dart:io';

import 'package:path/path.dart' as p;

import '../lib/setup.dart';

Future<void> main(List<String> args) async {
  try {
    final options = SetupOptions.parse(args);
    final repo = Repo(options.repoRoot ?? _findRepoRoot());
    const prompter = StdinPrompter();
    final answers = options.resolve(prompter);
    final report = SetupRunner(repo).run(answers, force: options.force);
    await const FirebaseConfigurator(
      commands: SystemCommandRunner(),
      prompter: prompter,
    ).run(repo, answers, report);

    stdout.writeln('\nDone:');
    for (final line in report.changes) {
      stdout.writeln('  - $line');
    }
    if (report.warnings.isNotEmpty) {
      stdout.writeln('\nCheck:');
      for (final line in report.warnings) {
        stdout.writeln('  ! $line');
      }
    }
    stdout.writeln('\nNext steps:');
    for (final line in report.nextSteps) {
      stdout.writeln('  * $line');
    }
  } on OptionsException catch (e) {
    stderr.writeln('Error: $e');
    exit(64);
  } on AnswerException catch (e) {
    stderr.writeln('Error: $e');
    exit(64);
  } on InputEndedException catch (e) {
    stderr.writeln('Error: $e');
    exit(64);
  } on AlreadyCustomizedException catch (e) {
    stderr.writeln('Error: $e');
    exit(1);
  }
}

String _findRepoRoot() {
  var dir = Directory.current.absolute;
  while (!File(p.join(dir.path, 'melos.yaml')).existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) return Directory.current.path;
    dir = parent;
  }
  return dir.path;
}
