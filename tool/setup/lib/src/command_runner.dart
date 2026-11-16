import 'dart:convert';
import 'dart:io';

/// Runs external tools, so the wizard can be tested without touching a real Firebase account.
abstract class CommandRunner {
  /// Whether [command] is installed.
  Future<bool> exists(String command);

  /// Runs the command and returns its standard output, or null when it failed to start or exited with an error.
  Future<String?> output(String command, List<String> args);

  /// Runs the command with its output shown to the user and returns the exit code.
  Future<int> run(String command, List<String> args,
      {String? workingDirectory});
}

class SystemCommandRunner implements CommandRunner {
  const SystemCommandRunner();

  @override
  Future<bool> exists(String command) async {
    final result = await Process.run('which', [command]);
    return result.exitCode == 0;
  }

  @override
  Future<String?> output(String command, List<String> args) async {
    try {
      final result = await Process.run(command, args, stdoutEncoding: utf8);
      return result.exitCode == 0 ? result.stdout as String : null;
    } on ProcessException {
      return null;
    }
  }

  @override
  Future<int> run(String command, List<String> args,
      {String? workingDirectory}) async {
    final process = await Process.start(command, args,
        workingDirectory: workingDirectory,
        mode: ProcessStartMode.inheritStdio);
    return process.exitCode;
  }
}
