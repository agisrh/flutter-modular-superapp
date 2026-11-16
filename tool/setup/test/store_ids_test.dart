import 'dart:io';

import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

SetupAnswers _answers({String? androidId, String? iosId}) => SetupAnswers(
      appName: 'Acme Ops',
      packageName: 'acme_ops',
      orgId: 'com.acme',
      uiKit: UiKit.tecta,
      envelope: EnvelopePreset.standard,
      loginIdentifier: LoginIdentifierKind.username,
      firebase: FirebaseMode.later,
      demoMode: true,
      baseUrls: const {
        'development': 'https://dev.acme.test',
        'staging': 'https://stg.acme.test',
        'production': 'https://api.acme.test',
      },
      androidId: androidId,
      iosId: iosId,
    );

void main() {
  group('ids per platform', () {
    test('default to org plus package', () {
      final a = _answers();
      expect(a.androidIdFor('production'), 'com.acme.acmeops');
      expect(a.iosIdFor('development'), 'com.acme.acmeops.dev');
    });

    test('use the ids of an app that exists, with the flavor suffixes', () {
      final a = _answers(
          androidId: 'id.kalogistics.mone.hub',
          iosId: 'id.kalogistics.mone-hub');
      expect(a.androidIdFor('staging'), 'id.kalogistics.mone.hub.stg');
      expect(a.iosIdFor('production'), 'id.kalogistics.mone-hub');
    });
  });

  group('validation', () {
    test('accepts real store ids', () {
      expect(SetupAnswers.validateAndroidId('id.kalogistics.mone.hub'),
          isNotEmpty);
      expect(SetupAnswers.validateIosId('id.kalogistics.mone-hub'), isNotEmpty);
    });

    test('rejects ids a store would refuse', () {
      expect(() => SetupAnswers.validateAndroidId('mone-hub'),
          throwsA(isA<AnswerException>()));
      expect(() => SetupAnswers.validateAndroidId('id.mone-hub.app'),
          throwsA(isA<AnswerException>()));
      expect(() => SetupAnswers.validateIosId('nodots'),
          throwsA(isA<AnswerException>()));
      expect(() => SetupAnswers.validateIosId('id.mone_hub'),
          throwsA(isA<AnswerException>()));
    });
  });

  group('questions', () {
    test('a new app is not asked for ids', () {
      final prompter = KeyedPrompter({'App name': 'Acme Ops'});
      final a = SetupOptions.parse([]).resolve(prompter);
      expect(a.androidId, isNull);
      expect(a.iosId, isNull);
      expect(prompter.asked.any((q) => q.contains('Android application id')),
          isFalse);
    });

    test(
        'an existing app is asked for both ids and the iOS one defaults to the Android one',
        () {
      final prompter = KeyedPrompter({
        'App name': 'Acme Ops',
        'already exist': 'y',
        'Android application id': 'id.kalogistics.mone.hub',
      });
      final a = SetupOptions.parse([]).resolve(prompter);
      expect(a.androidId, 'id.kalogistics.mone.hub');
      expect(a.iosId, 'id.kalogistics.mone.hub');
    });

    test('flags skip the question and are validated', () {
      final a = SetupOptions.parse([
        '--defaults',
        '--app-name',
        'Acme Ops',
        '--android-id',
        'id.kalogistics.mone.hub',
        '--ios-id',
        'id.kalogistics.mone-hub',
      ]).resolve(KeyedPrompter());
      expect(a.androidBaseId, 'id.kalogistics.mone.hub');
      expect(a.iosBaseId, 'id.kalogistics.mone-hub');
      expect(
          () => SetupOptions.parse(
                  ['--defaults', '--app-name', 'A', '--android-id', 'bad'])
              .resolve(KeyedPrompter()),
          throwsA(isA<AnswerException>()));
    });
  });

  group('written to the project', () {
    late Directory dir;
    late Repo repo;

    setUp(() {
      dir = copyRepo();
      repo = Repo(dir.path);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('Android and iOS get their own id and the placeholders match', () {
      SetupRunner(repo).run(
          _answers(
              androidId: 'id.kalogistics.mone.hub',
              iosId: 'id.kalogistics.mone-hub'),
          force: false);

      expect(repo.read('apps/main_app/android/app-config.properties'),
          startsWith('applicationId=id.kalogistics.mone.hub\n'));
      expect(repo.read('apps/main_app/ios/Flutter/AppConfig.xcconfig'),
          contains('APP_BUNDLE_ID = id.kalogistics.mone-hub'));
      expect(
          repo.read(
              'apps/main_app/android/app/src/staging/google-services.json'),
          contains('"package_name": "id.kalogistics.mone.hub.stg"'));
      expect(
          repo.read(
              'apps/main_app/ios/config/staging/GoogleService-Info.plist'),
          contains('id.kalogistics.mone-hub.stg'));
    });

    test('the flutterfire command uses the id of each platform', () {
      final args = FirebaseFiles.flutterfireArgs(
          _answers(
              androidId: 'id.kalogistics.mone.hub',
              iosId: 'id.kalogistics.mone-hub'),
          'production',
          'acme-prod');
      expect(args, contains('--android-package-name=id.kalogistics.mone.hub'));
      expect(args, contains('--ios-bundle-id=id.kalogistics.mone-hub'));
    });
  });
}
