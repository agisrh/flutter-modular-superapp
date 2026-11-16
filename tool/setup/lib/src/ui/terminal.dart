import 'dart:io';

/// Puts the terminal in a mode where single key presses arrive without Enter and without echo, and puts it back.
///
/// It uses `stty` on the controlling terminal. Ctrl+C is turned into a plain key (so the wizard can cancel cleanly and
/// restore the terminal) instead of a signal that would leave the terminal without echo. [enter] returns null when
/// there is no terminal or no `stty`, and the wizard then falls back to plain lines.
class Terminal {
  Terminal._(this._saved);

  final String _saved;

  static const _raw = 'stty -isig -icanon -echo min 1 time 0';

  /// Inside `dart run` standard output is not a terminal even when you are on one, so only the input and `/dev/tty`
  /// decide.
  static Terminal? enter() {
    if (Platform.isWindows || !stdin.hasTerminal) return null;
    final saved = _run('stty -g');
    if (saved == null || saved.isEmpty) return null;
    if (_run(_raw) == null) {
      _run('stty $saved');
      return null;
    }
    return Terminal._(saved);
  }

  /// The width of the terminal, or 80 when it cannot be read.
  static int columns() {
    final size = _run('stty size');
    final width = int.tryParse(size?.split(' ').last ?? '');
    return (width ?? 80).clamp(40, 100);
  }

  /// One key press, or -1 at the end of the input.
  int readByte() => stdin.readByteSync();

  /// Back to the normal mode, for a command that reads the terminal itself.
  void suspend() => _run('stty $_saved');

  void resume() => _run(_raw);

  /// Leaves the terminal as it was found.
  void restore() => suspend();

  static String? _run(String command) {
    final result = Process.runSync('sh', ['-c', '$command < /dev/tty']);
    return result.exitCode == 0 ? (result.stdout as String).trim() : null;
  }
}
