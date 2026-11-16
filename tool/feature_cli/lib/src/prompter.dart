import 'dart:io';

class PrompterEofException implements Exception {
  const PrompterEofException([
    this.message = 'Input ended. Provide --title or --no-menu.',
  ]);

  final String message;

  @override
  String toString() => message;
}

abstract class Prompter {
  bool get hasTerminal;

  /// Prompts user for input.
  /// If [required] is true, repeats prompt until non-empty input is received.
  /// If [defaultValue] is provided and user input is empty, returns [defaultValue].
  String prompt(
    String message, {
    String? defaultValue,
    bool required = false,
  });
}

class StdinPrompter implements Prompter {
  const StdinPrompter();

  @override
  bool get hasTerminal => stdin.hasTerminal;

  @override
  String prompt(
    String message, {
    String? defaultValue,
    bool required = false,
  }) {
    final promptSuffix = (defaultValue != null && defaultValue.isNotEmpty)
        ? ' [$defaultValue]: '
        : ': ';
    while (true) {
      stdout.write('$message$promptSuffix');
      final raw = stdin.readLineSync();
      if (raw == null) {
        if (defaultValue != null) {
          return defaultValue;
        }
        if (required) {
          throw PrompterEofException(
            'Input ended while asking for "$message". Provide it with a flag (for example --title) or use --no-menu.',
          );
        }
        return '';
      }
      final input = raw.trim();
      if (input.isNotEmpty) {
        return input;
      }
      if (defaultValue != null) {
        return defaultValue;
      }
      if (!required) {
        return '';
      }
      stdout.writeln('A value is required. Please try again.');
    }
  }
}
