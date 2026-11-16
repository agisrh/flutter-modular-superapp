import 'dart:io';

/// Thrown when input ends while a required answer is still missing.
class InputEndedException implements Exception {
  const InputEndedException(this.prompt);

  final String prompt;

  @override
  String toString() =>
      'Input ended while asking for "$prompt". Provide it with a flag.';
}

abstract class Prompter {
  bool get interactive;

  /// Asks [message]. An empty answer returns [defaultValue]; with no default the question repeats.
  /// End of input returns the default, or throws [InputEndedException] when there is none.
  String ask(String message, {String? defaultValue});
}

class StdinPrompter implements Prompter {
  const StdinPrompter();

  // On macOS a redirected input such as /dev/null still reports a terminal, so a read that hit the end of the
  // input also marks the session as not interactive.
  static var _inputEnded = false;

  @override
  bool get interactive => stdin.hasTerminal && !_inputEnded;

  @override
  String ask(String message, {String? defaultValue}) {
    final suffix = defaultValue == null ? ': ' : ' [$defaultValue]: ';
    while (true) {
      stdout.write('$message$suffix');
      final line = stdin.readLineSync();
      if (line == null) {
        _inputEnded = true;
        if (defaultValue != null) return defaultValue;
        throw InputEndedException(message);
      }
      if (line.trim().isNotEmpty) return line.trim();
      if (defaultValue != null) return defaultValue;
      stdout.writeln('A value is required.');
    }
  }
}
