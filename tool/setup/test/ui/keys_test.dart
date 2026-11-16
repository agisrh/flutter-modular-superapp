import 'package:setup/setup.dart';
import 'package:test/test.dart';

KeyReader reader(List<int> bytes) {
  var i = 0;
  return KeyReader(() => i < bytes.length ? bytes[i++] : -1);
}

void main() {
  test('typed characters, including UTF-8', () {
    final keys = reader([0x61, 0xC3, 0xA9]);
    expect(keys.next().char, 'a');
    expect(keys.next().char, 'é');
  });

  test('Enter, Backspace and Tab', () {
    final keys = reader([13, 10, 127, 8, 9]);
    expect(keys.next().kind, KeyKind.enter);
    expect(keys.next().kind, KeyKind.enter);
    expect(keys.next().kind, KeyKind.backspace);
    expect(keys.next().kind, KeyKind.backspace);
    expect(keys.next().kind, KeyKind.tab);
  });

  test('arrow keys in both escape forms', () {
    final keys = reader([27, 91, 65, 27, 91, 66, 27, 91, 67, 27, 79, 68]);
    expect(keys.next().kind, KeyKind.up);
    expect(keys.next().kind, KeyKind.down);
    expect(keys.next().kind, KeyKind.right);
    expect(keys.next().kind, KeyKind.left);
  });

  test('Ctrl+C, Ctrl+D and Ctrl+Z cancel, the end of the input is its own key',
      () {
    expect(reader([3]).next().kind, KeyKind.cancel);
    expect(reader([4]).next().kind, KeyKind.cancel);
    expect(reader([26]).next().kind, KeyKind.cancel);
    expect(reader([]).next().kind, KeyKind.eof);
  });

  test('keys with no meaning here are skipped', () {
    // Delete (ESC [ 3 ~), an unknown control byte, then the letter b.
    final keys = reader([27, 91, 51, 126, 1, 0x62]);
    expect(keys.next().char, 'b');
  });
}
