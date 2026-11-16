import 'package:setup/setup.dart';
import 'package:test/test.dart';

const _up = [27, 91, 65];
const _down = [27, 91, 66];
const _left = [27, 91, 68];
const _right = [27, 91, 67];
const _enter = [13];
const _ctrlC = [3];

List<int> _type(String text) => text.codeUnits;

class _Session {
  _Session(List<int> bytes,
      {Ansi ansi = const Ansi(colors: false), int columns = 80}) {
    var i = 0;
    prompter = TuiPrompter(
      keys: KeyReader(() => i < bytes.length ? bytes[i++] : -1),
      write: out.write,
      ansi: ansi,
      columns: columns,
    );
  }

  final out = StringBuffer();
  late final TuiPrompter prompter;
}

const _kits = [
  PromptChoice('tecta', 'tecta', 'the template design system'),
  PromptChoice('material', 'material', 'plain Material widgets'),
];

void main() {
  group('choose', () {
    test('Enter takes the default', () {
      final s = _Session(_enter);
      expect(
          s.prompter.choose('UI kit', _kits, defaultValue: 'tecta'), 'tecta');
    });

    test('arrow keys move, and wrap around', () {
      expect(
          _Session([..._down, ..._enter])
              .prompter
              .choose('UI kit', _kits, defaultValue: 'tecta'),
          'material');
      expect(
          _Session([..._up, ..._enter])
              .prompter
              .choose('UI kit', _kits, defaultValue: 'tecta'),
          'material');
      expect(
          _Session([..._down, ..._down, ..._enter])
              .prompter
              .choose('UI kit', _kits, defaultValue: 'tecta'),
          'tecta');
    });

    test('a number jumps to that option', () {
      final s = _Session([..._type('2'), ..._enter]);
      expect(s.prompter.choose('UI kit', _kits, defaultValue: 'tecta'),
          'material');
    });

    test(
        'shows the options with their meaning, then folds the answer into one line',
        () {
      final s = _Session([..._down, ..._enter]);
      s.prompter.choose('UI kit', _kits, defaultValue: 'tecta');

      final text = s.out.toString();
      expect(text, contains('the template design system'));
      expect(text, contains('plain Material widgets'));
      expect(text, contains('↑/↓ move'));
      expect(text, contains('✔ UI kit  material\n'));
    });
  });

  group('ask', () {
    test('returns what was typed, with Backspace working', () {
      final s = _Session([..._type('abx'), 127, ..._type('c'), ..._enter]);
      expect(s.prompter.ask('Name'), 'abc');
      expect(s.out.toString(), endsWith('✔ Name  abc\n'));
    });

    test('an empty answer takes the default, which is shown', () {
      final s = _Session(_enter);
      expect(s.prompter.ask('Package', defaultValue: 'superapp'), 'superapp');
      expect(s.out.toString(), contains('superapp'));
    });

    test('without a default an empty answer asks again with a message', () {
      final s = _Session([..._enter, ..._type('x'), ..._enter]);
      expect(s.prompter.ask('Name'), 'x');
      expect(s.out.toString(), contains('A value is required.'));
    });

    test('an empty default means empty is allowed', () {
      final s = _Session(_enter);
      expect(
          s.prompter.ask('Remote URL (empty = set it later)', defaultValue: ''),
          '');
      expect(s.out.toString(), isNot(contains('A value is required.')));
      expect(s.out.toString(),
          contains('✔ Remote URL (empty = set it later)  (left empty)'));
    });

    test('an empty default still takes what was typed', () {
      final s = _Session([..._type('acme-dev'), ..._enter]);
      expect(s.prompter.ask('Project id', defaultValue: ''), 'acme-dev');
    });

    test('no default at all still makes an answer required', () {
      final s = _Session([..._enter, ..._type('x'), ..._enter]);
      expect(s.prompter.ask('Name'), 'x');
      expect(s.out.toString(), contains('A value is required.'));
    });

    test('an answer the check rejects is explained and asked again', () {
      final s = _Session([
        ..._type('bad'),
        ..._enter,
        127,
        127,
        127,
        ..._type('ok'),
        ..._enter
      ]);
      final answer = s.prompter
          .ask('Id', check: (a) => a.contains('bad') ? 'Not an id.' : null);
      expect(answer, 'ok');
      expect(s.out.toString(), contains('Not an id.'));
    });

    test('Ctrl+C cancels and shows the cursor again', () {
      final s = _Session(_ctrlC);
      expect(() => s.prompter.ask('Name'), throwsA(isA<CancelledException>()));
      expect(s.out.toString(), contains(Ansi.showCursor));
    });

    test('the end of the input is reported instead of guessing', () {
      expect(() => _Session([]).prompter.ask('Name', defaultValue: 'x'),
          throwsA(isA<InputEndedException>()));
    });
  });

  group('yesNo', () {
    test('Enter takes the default, y and n answer, arrows switch', () {
      expect(_Session(_enter).prompter.yesNo('Go?', defaultYes: true), isTrue);
      expect(
          _Session(_enter).prompter.yesNo('Go?', defaultYes: false), isFalse);
      expect(
          _Session([..._type('n'), ..._enter])
              .prompter
              .yesNo('Go?', defaultYes: true),
          isFalse);
      expect(
          _Session([..._type('Y'), ..._enter])
              .prompter
              .yesNo('Go?', defaultYes: false),
          isTrue);
      expect(
          _Session([..._right, ..._enter])
              .prompter
              .yesNo('Go?', defaultYes: true),
          isFalse);
      expect(
          _Session([..._left, ..._enter])
              .prompter
              .yesNo('Go?', defaultYes: false),
          isTrue);
    });

    test('Ctrl+C cancels', () {
      expect(() => _Session(_ctrlC).prompter.yesNo('Go?', defaultYes: true),
          throwsA(isA<CancelledException>()));
    });

    test('the end of the input never approves anything', () {
      expect(() => _Session([]).prompter.confirm('Delete?', defaultYes: true),
          throwsA(isA<InputEndedException>()));
    });
  });

  group('text', () {
    test('headings and notes', () {
      final s = _Session([]);
      s.prompter.heading('Firebase');
      s.prompter.note('Create the project first.', important: true);
      s.prompter.note('Plain note.');

      expect(s.out.toString(), contains('── Firebase'));
      expect(s.out.toString(), contains('▲ Create the project first.'));
      expect('▲'.allMatches(s.out.toString()), hasLength(1));
      expect(s.out.toString(), contains('│ Plain note.'));
    });

    test('long notes wrap to the terminal width', () {
      final s = _Session([], columns: 30);
      s.prompter.note('one two three four five six seven eight nine ten');
      final lines = s.out.toString().trimRight().split('\n');
      expect(lines.length, greaterThan(1));
      expect(lines.every((l) => l.length <= 30), isTrue);
    });

    test('colors are only emitted when they are on', () {
      final plain = _Session(_enter);
      plain.prompter.choose('UI kit', _kits, defaultValue: 'tecta');
      expect(plain.out.toString(), isNot(contains('\x1b[0m')));
      expect(plain.out.toString(), isNot(contains('\x1b[36m')));

      final colored = _Session(_enter, ansi: const Ansi());
      colored.prompter.choose('UI kit', _kits, defaultValue: 'tecta');
      expect(colored.out.toString(), contains('\x1b[36m'));
    });
  });
}
