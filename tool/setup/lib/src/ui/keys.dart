import 'dart:convert';

enum KeyKind { char, enter, backspace, up, down, left, right, tab, cancel, eof }

class Key {
  const Key(this.kind, [this.char = '']);

  final KeyKind kind;

  /// The typed character, for [KeyKind.char].
  final String char;
}

/// Turns the bytes of a terminal in raw mode into keys. [readByte] returns -1 at the end of the input.
///
/// Arrow keys arrive as the escape sequences `ESC [ A` to `ESC [ D`. A lone Esc waits for the next byte, so it is
/// not used for anything.
class KeyReader {
  KeyReader(this._readByte);

  final int Function() _readByte;

  /// The next key; [KeyKind.cancel] for Ctrl+C, Ctrl+D and Ctrl+Z, [KeyKind.eof] at the end of the input.
  Key next() {
    while (true) {
      final b = _readByte();
      if (b < 0) return const Key(KeyKind.eof);
      if (b == 3 || b == 4 || b == 26) return const Key(KeyKind.cancel);
      if (b == 13 || b == 10) return const Key(KeyKind.enter);
      if (b == 127 || b == 8) return const Key(KeyKind.backspace);
      if (b == 9) return const Key(KeyKind.tab);
      if (b == 27) {
        final key = _escape();
        if (key != null) return key;
        continue;
      }
      if (b < 32) continue;
      return Key(KeyKind.char, _character(b));
    }
  }

  Key? _escape() {
    final intro = _readByte();
    if (intro != 91 && intro != 79) return null;
    var last = _readByte();
    while (last >= 0x30 && last <= 0x3F) {
      last = _readByte();
    }
    return switch (last) {
      65 => const Key(KeyKind.up),
      66 => const Key(KeyKind.down),
      67 => const Key(KeyKind.right),
      68 => const Key(KeyKind.left),
      _ => null,
    };
  }

  String _character(int first) {
    final extra =
        first >= 0xF0 ? 3 : (first >= 0xE0 ? 2 : (first >= 0xC0 ? 1 : 0));
    final bytes = [first, for (var i = 0; i < extra; i++) _readByte()];
    return utf8.decode(bytes, allowMalformed: true);
  }
}
