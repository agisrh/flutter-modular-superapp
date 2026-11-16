import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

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
    expect(o.firebase, FirebaseMode.none);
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
        () => o.resolve(ScriptedPrompter([])),
        throwsA(isA<OptionsException>()
            .having((e) => e.message, 'message', contains('--app-name'))));
  });

  test('--defaults fills everything else', () {
    final a = SetupOptions.parse(['--defaults', '--app-name', 'Acme Ops'])
        .resolve(ScriptedPrompter([]));
    expect(a.packageName, 'acme_ops');
    expect(a.orgId, 'com.example');
    expect(a.applicationId, 'com.example.acmeops');
    expect(a.uiKit, UiKit.tecta);
    expect(a.loginIdentifier, LoginIdentifierKind.email);
    expect(a.firebase, FirebaseMode.later);
    expect(a.demoMode, isTrue);
  });

  test('interactive mode asks only for what flags did not give', () {
    final prompter = KeyedPrompter();
    SetupOptions.parse(['--app-name', 'Acme Ops']).resolve(prompter);
    expect(prompter.asked.any((q) => q.contains('App name')), isFalse);
    expect(prompter.asked.any((q) => q.contains('Base URL for production')),
        isTrue);
  });

  test('every question comes with a short explanation', () {
    final prompter = KeyedPrompter({'App name': 'Acme Ops'});
    SetupOptions.parse([]).resolve(prompter);

    final text = prompter.notes.join('\n');
    for (final hint in [
      'shown under the app icon',
      'internal Dart package name',
      'reverse domain',
      'demo mode answers without a server',
      'What your users type to sign in',
      'Firebase console',
      'MIT license in its author',
      'Demo mode answers API calls',
    ]) {
      expect(text, contains(hint));
    }
    expect(prompter.headings, containsAll(['Your app', 'Backend', 'Firebase']));
  });

  group('Firebase flags', () {
    test('a bare --firebase means now, and a mode can be named', () {
      expect(SetupOptions.parse(['--firebase']).firebase, FirebaseMode.now);
      expect(SetupOptions.parse(['--firebase', '--defaults']).firebase,
          FirebaseMode.now);
      expect(SetupOptions.parse(['--firebase', 'later']).firebase,
          FirebaseMode.later);
      expect(SetupOptions.parse(['--firebase', 'none']).firebase,
          FirebaseMode.none);
    });

    test('reads the project ids and the run flag', () {
      final o = SetupOptions.parse([
        '--firebase',
        'now',
        '--firebase-project-development',
        'acme-dev',
        '--run-flutterfire',
      ]);
      expect(o.firebaseProjects, {'development': 'acme-dev'});
      expect(o.runFlutterfire, isTrue);
      expect(() => SetupOptions.parse(['--firebase-project-qa', 'x']),
          throwsA(isA<OptionsException>()));
    });

    test('--defaults never asks about Firebase and picks later', () {
      final prompter = ScriptedPrompter([]);
      final a = SetupOptions.parse(['--defaults', '--app-name', 'Acme Ops'])
          .resolve(prompter);
      expect(a.firebase, FirebaseMode.later);
      expect(prompter.asked.any((q) => q.contains('Firebase')), isFalse);
    });

    test('now asks for the project ids that were not given', () {
      final prompter = ScriptedPrompter(['now', 'acme-dev', '', 'acme-prod']);
      final choice = FirebaseChoice.resolve(prompter,
          interactive: true, projects: const {'production': 'given'});
      expect(choice.mode, FirebaseMode.now);
      expect(
          choice.projects, {'development': 'acme-dev', 'production': 'given'});
      expect(
          prompter.asked.where((q) => q.contains('project id')), hasLength(2));
    });

    test('later and none ask for no project ids', () {
      final prompter = ScriptedPrompter(['later']);
      final choice = FirebaseChoice.resolve(prompter, interactive: true);
      expect(choice.mode, FirebaseMode.later);
      expect(choice.projects, isEmpty);
      expect(prompter.asked, hasLength(1));
    });
  });

  test('invalid flag values fail before any question', () {
    final prompter = ScriptedPrompter([]);
    expect(
        () => SetupOptions.parse(['--package', 'Bad-Name']).resolve(prompter),
        throwsA(isA<AnswerException>()));
    expect(prompter.asked, isEmpty);
  });
}
