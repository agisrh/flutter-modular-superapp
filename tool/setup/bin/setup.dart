import 'dart:io';

import 'package:path/path.dart' as p;

import '../lib/setup.dart';

Future<void> main(List<String> args) async {
  exitCode = await _run(args);
}

Future<int> _run(List<String> args) async {
  Terminal? terminal;
  try {
    final options = SetupOptions.parse(args);
    final repo = Repo(options.repoRoot ?? _findRepoRoot());

    // Arrow keys and colors on a real terminal; plain lines for pipes, scripts and --plain.
    terminal = options.plain ? null : Terminal.enter();
    final ansi = Ansi(colors: terminal != null && Ansi.allowed());
    final Prompter prompter = terminal == null
        ? const StdinPrompter()
        : TuiPrompter(
            keys: KeyReader(terminal.readByte),
            write: stdout.write,
            ansi: ansi,
            columns: Terminal.columns(),
          );
    final CommandRunner commands = terminal == null
        ? const SystemCommandRunner()
        : TerminalCommandRunner(const SystemCommandRunner(), terminal);
    final printer = ReportPrinter(ansi, stdout.write);

    printer.banner();
    stdout.writeln(
        Preflight.format(await Preflight(commands).run(repo), ansi: ansi));
    final answers = options.resolve(prompter);
    final report = SetupRunner(repo).run(answers, force: options.force);
    await GitSetup(
            commands: commands, prompter: prompter, actions: options.post)
        .run(repo, report);
    await FirebaseConfigurator(commands: commands, prompter: prompter)
        .run(repo, answers, report);
    await FinishSetup(
      commands: commands,
      prompter: prompter,
      runSetup: options.post.runSetup,
    ).run(repo, report);
    printer.report(report);
    return 0;
  } on OptionsException catch (e) {
    stderr.writeln('Error: $e');
    return 64;
  } on AnswerException catch (e) {
    stderr.writeln('Error: $e');
    return 64;
  } on InputEndedException catch (e) {
    stderr.writeln('Error: $e');
    return 64;
  } on CancelledException catch (e) {
    stderr.writeln('$e');
    return 130;
  } on AlreadyCustomizedException catch (e) {
    stderr.writeln('Error: $e');
    return 1;
  } finally {
    terminal?.restore();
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
