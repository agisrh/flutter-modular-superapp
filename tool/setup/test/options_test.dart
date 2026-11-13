import 'package:setup/setup.dart';
import 'package:test/test.dart';

class _Scripted implements Prompter {
  _Scripted(this.answers);

  final List<String> answers;
  final asked = <String>[];

  @override
  bool get interactive => true;

  @override
  String ask(String question, {String? defaultValue}) {
    asked.add(question);
    final next = answers.isEmpty ? '' : answers.removeAt(0);
    return next.isEmpty ? (defaultValue ?? '') : next;
  }
}

void main() {
  test('parses flags', () {
    final o = SetupOptions.parse([
      '--app-name',
      'Acme Ops',
      '--package',
      'acme_ops',
      '--org',
      'com.acme',
      '--ui-kit',
      'material',
      '--no-firebase',
      '--envelope',
      'raw',
      '--base-url-staging',
      'https://stg.acme.test',
      '--defaults',
    ]);
    expect(o.uiKit, UiKit.material);
    expect(o.envelope, EnvelopePreset.raw);
    expect(o.firebase, false);
    expect(o.baseUrls['staging'], 'https://stg.acme.test');
    expect(o.useDefaults, isTrue);
  });

  test('rejects unknown options and flavors', () {
    expect(
        () => SetupOptions.parse(['--nope']), throwsA(isA<OptionsException>()));
    expect(() => SetupOptions.parse(['--base-url-qa', 'https://x.test']),
        throwsA(isA<OptionsException>()));
    expect(() => SetupOptions.parse(['--login-identifier', 'phone']),
        throwsA(isA<OptionsException>()));
    expect(() => SetupOptions.parse(['--ui-kit', 'cupertino']),
        throwsA(isA<OptionsException>()));
  });

  test('--defaults without an app name names the missing flag', () {
    final o = SetupOptions.parse(['--defaults']);
    expect(
        () => o.resolve(_Scripted([])),
        throwsA(isA<OptionsException>()
            .having((e) => e.message, 'message', contains('--app-name'))));
  });

  test('--defaults fills everything else', () {
    final a = SetupOptions.parse(['--defaults', '--app-name', 'Acme Ops'])
        .resolve(_Scripted([]));
    expect(a.packageName, 'acme_ops');
    expect(a.orgId, 'com.example');
    expect(a.applicationId, 'com.example.acmeops');
    expect(a.uiKit, UiKit.tecta);
    expect(a.loginIdentifier, LoginIdentifierKind.email);
    expect(a.firebase, isFalse);
    expect(a.demoMode, isTrue);
  });

  test('interactive mode asks only for what flags did not give', () {
    final prompter = _Scripted(['', '', '', '', '', '', 'n', 'n']);
    SetupOptions.parse(['--app-name', 'Acme Ops']).resolve(prompter);
    expect(prompter.asked.any((q) => q.contains('App name')), isFalse);
    expect(prompter.asked.any((q) => q.contains('Base URL for production')),
        isTrue);
  });

  test('invalid flag values fail before any question', () {
    final prompter = _Scripted([]);
    expect(
        () => SetupOptions.parse(['--package', 'Bad-Name']).resolve(prompter),
        throwsA(isA<AnswerException>()));
    expect(prompter.asked, isEmpty);
  });
}
