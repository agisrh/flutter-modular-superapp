import 'dart:io';

/// Thrown when input ends while a required answer is still missing.
class InputEndedException implements Exception {
  const InputEndedException(this.prompt);

  final String prompt;

  @override
  String toString() =>
      'Input ended while asking for "$prompt". Provide it with a flag.';
}

/// Thrown when the owner cancels with Ctrl+C. Nothing has been written at that point.
class CancelledException implements Exception {
  const CancelledException();

  @override
  String toString() => 'Cancelled. No file was changed.';
}

/// One option of a [Prompter.choose] question.
class PromptChoice {
  const PromptChoice(this.value, this.label, [this.description = '']);

  /// What `choose` returns.
  final String value;
  final String label;

  /// One short line that says what the option means.
  final String description;
}

/// Checks an answer; returns the message to show when it is not acceptable, or null.
typedef AnswerCheck = String? Function(String answer);

/// How the wizard talks to the owner. A terminal gets arrow keys and colors, a pipe or a script gets plain lines.
abstract class Prompter {
  bool get interactive;

  /// True once a read hit the end of the input. Answers after that are only the questions' defaults.
  bool get inputEnded;

  /// A title for the next group of questions.
  void heading(String text);

  /// A short explanation before a question; [important] marks something to read before answering.
  void note(String text, {bool important = false});

  /// Asks [message]. An empty answer returns [defaultValue]; with no default the question repeats. An answer [check]
  /// rejects is asked again with its message. End of input returns the default, or throws [InputEndedException].
  String ask(String message, {String? defaultValue, AnswerCheck? check});

  /// Asks the owner to pick one of [choices] and returns its value.
  String choose(String question, List<PromptChoice> choices,
      {required String defaultValue});

  /// A preference: the end of the input takes the default.
  bool yesNo(String question, {required bool defaultYes});
}

extension PrompterConfirm on Prompter {
  /// Approval of an action. The end of the input is never a yes, whatever the default is, so a script that closes the
  /// input cannot approve anything by accident.
  bool confirm(String question, {required bool defaultYes}) =>
      yesNo(question, defaultYes: defaultYes) && !inputEnded;
}

/// Plain lines on standard input and output: for pipes, scripts and terminals that cannot do more.
class StdinPrompter implements Prompter {
  const StdinPrompter();

  // On macOS a redirected input such as /dev/null still reports a terminal, so a read that hit the end of the
  // input also marks the session as not interactive.
  static var _inputEnded = false;

  @override
  bool get interactive => stdin.hasTerminal && !_inputEnded;

  @override
  bool get inputEnded => _inputEnded;

  @override
  void heading(String text) => stdout.writeln('\n== $text ==');

  @override
  void note(String text, {bool important = false}) =>
      stdout.writeln(important ? '\n! $text' : '\n$text');

  @override
  String ask(String message, {String? defaultValue, AnswerCheck? check}) {
    final suffix = defaultValue == null ? ': ' : ' [$defaultValue]: ';
    while (true) {
      stdout.write('$message$suffix');
      final line = stdin.readLineSync();
      if (line == null) {
        _inputEnded = true;
        if (defaultValue != null) return defaultValue;
        throw InputEndedException(message);
      }
      final answer = line.trim().isNotEmpty ? line.trim() : defaultValue;
      if (answer == null) {
        stdout.writeln('A value is required.');
        continue;
      }
      final problem = check?.call(answer);
      if (problem == null) return answer;
      stdout.writeln(problem);
      if (_inputEnded) throw InputEndedException(message);
    }
  }

  @override
  String choose(String question, List<PromptChoice> choices,
      {required String defaultValue}) {
    stdout.writeln('\n$question');
    for (var i = 0; i < choices.length; i++) {
      final c = choices[i];
      final text = c.description.isEmpty ? '' : ' - ${c.description}';
      stdout.writeln('  ${i + 1}) ${c.value}$text');
    }
    final answer = ask('Choose a name or a number',
        defaultValue: defaultValue,
        check: (a) => _pick(choices, a) == null
            ? 'Please answer one of: ${choices.map((c) => c.value).join(', ')}.'
            : null);
    return _pick(choices, answer)!;
  }

  static String? _pick(List<PromptChoice> choices, String answer) {
    final number = int.tryParse(answer);
    if (number != null && number >= 1 && number <= choices.length) {
      return choices[number - 1].value;
    }
    return choices
        .where((c) => c.value == answer.toLowerCase())
        .firstOrNull
        ?.value;
  }

  @override
  bool yesNo(String question, {required bool defaultYes}) =>
      ask('$question (${defaultYes ? 'Y/n' : 'y/N'})',
              defaultValue: defaultYes ? 'y' : 'n')
          .toLowerCase()
          .startsWith('y');
}
