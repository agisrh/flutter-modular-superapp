import '../command_runner.dart';
import 'terminal.dart';

/// Runs external commands with the terminal in its normal mode, because tools such as `flutterfire` and `fvm` read the
/// keyboard themselves. The wizard's own mode is put back afterwards.
class TerminalCommandRunner implements CommandRunner {
  const TerminalCommandRunner(this.inner, this.terminal);

  final CommandRunner inner;
  final Terminal terminal;

  @override
  Future<bool> exists(String command) => inner.exists(command);

  @override
  Future<String?> output(String command, List<String> args) =>
      inner.output(command, args);

  @override
  Future<int> run(String command, List<String> args,
      {String? workingDirectory}) async {
    terminal.suspend();
    try {
      return await inner.run(command, args, workingDirectory: workingDirectory);
    } finally {
      terminal.resume();
    }
  }
}
