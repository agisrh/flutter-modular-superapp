import 'dart:io';

/// Colors and cursor control. With [colors] off every method returns the text unchanged, so output stays plain for
/// `NO_COLOR`, dumb terminals and logs.
class Ansi {
  const Ansi({this.colors = true});

  final bool colors;

  /// Whether the owner has not turned colors off (`NO_COLOR`) and the terminal is not a dumb one.
  static bool allowed() =>
      !Platform.environment.containsKey('NO_COLOR') &&
      Platform.environment['TERM'] != 'dumb';

  String _wrap(String code, String text) =>
      colors ? '\x1b[${code}m$text\x1b[0m' : text;

  String bold(String text) => _wrap('1', text);
  String dim(String text) => _wrap('2', text);
  String red(String text) => _wrap('31', text);
  String green(String text) => _wrap('32', text);
  String yellow(String text) => _wrap('33', text);
  String cyan(String text) => _wrap('36', text);
  String gray(String text) => _wrap('90', text);

  static const hideCursor = '\x1b[?25l';
  static const showCursor = '\x1b[?25h';
  static const clearToEnd = '\x1b[J';

  /// Moves the cursor up [lines] lines.
  static String up(int lines) => lines > 0 ? '\x1b[${lines}A' : '';
}
