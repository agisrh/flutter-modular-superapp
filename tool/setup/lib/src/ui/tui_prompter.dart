import '../prompter.dart';
import 'ansi.dart';
import 'keys.dart';

/// Questions in a terminal that can do more than lines: arrow keys to choose, an input you can edit, colors, and
/// every answered question folded into one line, as in the Laravel installer. Ctrl+C cancels before anything is
/// written.
class TuiPrompter implements Prompter {
  TuiPrompter({
    required this.keys,
    required this.write,
    this.ansi = const Ansi(),
    this.columns = 80,
  });

  final KeyReader keys;
  final void Function(String) write;
  final Ansi ansi;
  final int columns;

  @override
  bool get interactive => true;

  @override
  bool get inputEnded => false;

  @override
  void heading(String text) => write('\n${ansi.bold(ansi.cyan('── $text'))}\n');

  @override
  void note(String text, {bool important = false}) {
    final lines = _wrap(text, columns - 4);
    for (var i = 0; i < lines.length; i++) {
      final mark =
          important ? (i == 0 ? ansi.yellow('▲') : ' ') : ansi.gray('│');
      write('$mark ${important ? lines[i] : ansi.dim(lines[i])}\n');
    }
  }

  @override
  String ask(String message, {String? defaultValue, AnswerCheck? check}) {
    var typed = '';
    String? error;
    var drawn = 0;
    while (true) {
      final shown = typed.isEmpty ? ansi.dim(defaultValue ?? '') : typed;
      drawn = _paint([
        '${ansi.cyan('◆')} ${ansi.bold(message)}',
        '${ansi.gray('│')} $shown${ansi.cyan('▎')}',
        if (error != null) ansi.red('▲ $error'),
      ], drawn);
      final key = keys.next();
      switch (key.kind) {
        case KeyKind.cancel:
          throw _cancel();
        case KeyKind.eof:
          throw _ended(message);
        case KeyKind.char:
          typed += key.char;
          error = null;
        case KeyKind.backspace:
          typed = typed.isEmpty
              ? ''
              : String.fromCharCodes(typed.runes.toList()..removeLast());
          error = null;
        case KeyKind.enter:
          final answer = typed.trim().isEmpty ? defaultValue : typed.trim();
          // Only a missing default makes an answer required; an empty default ("") means empty is fine.
          if (answer == null) {
            error = 'A value is required.';
            continue;
          }
          final problem = check?.call(answer);
          if (problem != null) {
            error = problem;
            continue;
          }
          _fold(message, answer, drawn);
          return answer;
        default:
          break;
      }
    }
  }

  @override
  String choose(String question, List<PromptChoice> choices,
      {required String defaultValue}) {
    var index = choices.indexWhere((c) => c.value == defaultValue);
    if (index < 0) index = 0;
    final width =
        choices.fold<int>(0, (m, c) => c.label.length > m ? c.label.length : m);
    var drawn = 0;
    write(Ansi.hideCursor);
    try {
      while (true) {
        drawn = _paint([
          '${ansi.cyan('◆')} ${ansi.bold(question)}',
          for (var i = 0; i < choices.length; i++)
            '${ansi.gray('│')} ${i == index ? ansi.cyan('●') : ansi.dim('○')} '
                '${i == index ? ansi.bold(choices[i].label.padRight(width)) : choices[i].label.padRight(width)}'
                '${choices[i].description.isEmpty ? '' : ansi.dim('  ${choices[i].description}')}',
          ansi.gray('└ ↑/↓ move · Enter select'),
        ], drawn);
        final key = keys.next();
        switch (key.kind) {
          case KeyKind.cancel:
            throw _cancel();
          case KeyKind.eof:
            throw _ended(question);
          case KeyKind.up:
            index = (index - 1 + choices.length) % choices.length;
          case KeyKind.down || KeyKind.tab:
            index = (index + 1) % choices.length;
          case KeyKind.char:
            final number = int.tryParse(key.char);
            if (key.char == 'k')
              index = (index - 1 + choices.length) % choices.length;
            if (key.char == 'j') index = (index + 1) % choices.length;
            if (number != null && number >= 1 && number <= choices.length)
              index = number - 1;
          case KeyKind.enter:
            _fold(question, choices[index].label, drawn);
            return choices[index].value;
          default:
            break;
        }
      }
    } finally {
      write(Ansi.showCursor);
    }
  }

  @override
  bool yesNo(String question, {required bool defaultYes}) {
    var yes = defaultYes;
    var drawn = 0;
    write(Ansi.hideCursor);
    try {
      while (true) {
        drawn = _paint([
          '${ansi.cyan('◆')} ${ansi.bold(question)}',
          '${ansi.gray('│')} ${yes ? ansi.cyan('● Yes') : ansi.dim('○ Yes')}   ${yes ? ansi.dim('○ No') : ansi.cyan('● No')}',
          ansi.gray('└ ←/→ switch · y/n · Enter confirm'),
        ], drawn);
        final key = keys.next();
        switch (key.kind) {
          case KeyKind.cancel:
            throw _cancel();
          case KeyKind.eof:
            throw _ended(question);
          case KeyKind.left || KeyKind.right || KeyKind.tab:
            yes = !yes;
          case KeyKind.char:
            if (key.char.toLowerCase() == 'y') yes = true;
            if (key.char.toLowerCase() == 'n') yes = false;
          case KeyKind.enter:
            _fold(question, yes ? 'Yes' : 'No', drawn);
            return yes;
          default:
            break;
        }
      }
    } finally {
      write(Ansi.showCursor);
    }
  }

  /// Draws [lines] over the [previous] lines of the same question and returns how many lines it now occupies. The cursor
  /// stays at the end of the last line.
  int _paint(List<String> lines, int previous) {
    write(
        '${previous > 0 ? '\r${Ansi.up(previous - 1)}${Ansi.clearToEnd}' : ''}${lines.join('\n')}');
    return lines.length;
  }

  /// Replaces the question by one line with its answer.
  void _fold(String question, String answer, int drawn) {
    write('\r${Ansi.up(drawn - 1)}${Ansi.clearToEnd}'
        '${ansi.green('✔')} ${ansi.dim(question)}  '
        '${answer.isEmpty ? ansi.dim('(left empty)') : ansi.cyan(answer)}\n');
  }

  InputEndedException _ended(String question) {
    write('${Ansi.showCursor}\n');
    return InputEndedException(question);
  }

  CancelledException _cancel() {
    write('${Ansi.showCursor}\n');
    return const CancelledException();
  }

  List<String> _wrap(String text, int width) {
    final lines = <String>[];
    for (final paragraph in text.split('\n')) {
      var line = '';
      for (final word in paragraph.split(' ')) {
        if (line.isNotEmpty && line.length + 1 + word.length > width) {
          lines.add(line);
          line = word;
        } else {
          line = line.isEmpty ? word : '$line $word';
        }
      }
      lines.add(line);
    }
    return lines;
  }
}
