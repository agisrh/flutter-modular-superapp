import 'package:feature_cli/feature_cli.dart';

class MockPrompter implements Prompter {
  MockPrompter({
    this.answers = const [],
    this.hasTerminal = true,
    this.eof = false,
    this.eofReturnsDefault = false,
  });

  final List<String> answers;
  final List<String> promptsAsked = [];
  final bool hasTerminal;
  final bool eof;
  final bool eofReturnsDefault;
  int _index = 0;

  @override
  String prompt(
    String message, {
    String? defaultValue,
    bool required = false,
  }) {
    if (eof && _index >= answers.length) {
      promptsAsked.add(message);
      if (eofReturnsDefault) {
        if (defaultValue != null) return defaultValue;
        if (!required) return '';
      }
      throw PrompterEofException(
        'Input ended while asking for "$message". Provide it with a flag (for example --title) or use --no-menu.',
      );
    }
    if (_index >= answers.length) {
      promptsAsked.add(message);
      if (defaultValue != null) return defaultValue;
      if (!required) return '';
      throw StateError(
          'No more answers provided for required prompt "$message".');
    }
    while (_index < answers.length) {
      promptsAsked.add(message);
      final input = answers[_index++].trim();
      if (input.isNotEmpty) {
        return input;
      }
      if (defaultValue != null) {
        return defaultValue;
      }
      if (!required) {
        return '';
      }
      // If required and empty, loops to next answer
    }
    if (eof) {
      if (eofReturnsDefault) {
        if (defaultValue != null) return defaultValue;
        if (!required) return '';
      }
      throw PrompterEofException(
        'Input ended while asking for "$message". Provide it with a flag (for example --title) or use --no-menu.',
      );
    }
    if (defaultValue != null) return defaultValue;
    if (!required) return '';
    throw StateError(
        'No more answers provided for required prompt "$message".');
  }
}
