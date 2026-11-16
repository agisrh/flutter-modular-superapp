import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:setup/setup.dart';
import 'package:test/test.dart';

import 'support.dart';

SetupAnswers answers(
        {UiKit kit = UiKit.material,
        EnvelopePreset envelope = EnvelopePreset.raw,
        LoginIdentifierKind login = LoginIdentifierKind.username,
        FirebaseMode firebase = FirebaseMode.none}) =>
    SetupAnswers(
      appName: 'Acme Ops',
      packageName: 'acme_ops',
      orgId: 'com.acme',
      uiKit: kit,
      envelope: envelope,
      loginIdentifier: login,
      firebase: firebase,
      demoMode: true,
      baseUrls: {
        'development': 'https://dev.acme.test',
        'staging': 'https://stg.acme.test',
        'production': 'https://api.acme.test',
      },
    );

void main() {
  late Directory dir;
  late Repo repo;

  setUp(() {
    dir = copyRepo();
    repo = Repo(dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('renames the package and the app class everywhere', () {
    SetupRunner(repo).run(answers(), force: false);
    expect(repo.read('apps/main_app/pubspec.yaml'), contains('name: acme_ops'));
    final leftovers = [
      ...repo.files('apps', {'.dart'}),
      ...repo.files('packages', {'.dart'})
    ].where((f) {
      final text = repo.read(f);
      return text.contains('package:superapp/') || text.contains('SuperApp');
    });
    expect(leftovers, isEmpty);
  });

  test('writes the Android identifiers', () {
    SetupRunner(repo).run(answers(), force: false);
    expect(repo.read('apps/main_app/android/app-config.properties'),
        'applicationId=com.acme.acmeops\nappName=Acme Ops\n');
  });

  test('material kit removes the tecta kit and its dependency', () {
    SetupRunner(repo).run(answers(), force: false);
    expect(repo.read('packages/core/core_ui/pubspec.yaml'),
        isNot(contains('tecta_ui')));
    expect(repo.read('packages/core/core_ui/lib/src/kit/kit.dart'),
        contains('material'));
  });

  test('tecta kit keeps the dependency', () {
    SetupRunner(repo).run(answers(kit: UiKit.tecta), force: false);
    expect(
        repo.read('packages/core/core_ui/pubspec.yaml'), contains('tecta_ui'));
  });

  test('raw envelope switches the registration', () {
    SetupRunner(repo).run(answers(), force: false);
    expect(repo.read('apps/main_app/lib/di/injection.dart'),
        contains('RawEnvelope'));
  });

  test('writes one config per flavor with the right keys', () {
    SetupRunner(repo).run(answers(), force: false);
    final dev = repo.read('apps/main_app/configs/development.json');
    final prod = repo.read('apps/main_app/configs/production.json');
    expect(dev, contains('https://dev.acme.test'));
    expect(dev, contains('DEMO_MODE'));
    expect(prod, contains('https://api.acme.test'));
    expect(prod, contains('"DEMO_MODE": false'));
  });

  group('Firebase', () {
    const pubspec = 'apps/main_app/pubspec.yaml';
    const injection = 'apps/main_app/lib/di/injection.dart';

    test(
        'without Firebase the core_firebase package and its wiring are removed',
        () {
      final report = SetupRunner(repo).run(answers(), force: false);
      expect(repo.exists('packages/core/core_firebase'), isFalse);
      expect(repo.read(pubspec), isNot(contains('core_firebase')));
      expect(repo.read(injection), isNot(contains('Firebase')));
      expect(repo.read(injection), isNot(contains('firebase:')));
      expect(report.nextSteps.any((s) => s.contains('flutterfire')), isFalse);
    });

    test('without Firebase the native Firebase hooks are removed', () {
      SetupRunner(repo).run(answers(), force: false);
      for (final gradle in [
        'apps/main_app/android/app/build.gradle.kts',
        'apps/main_app/android/settings.gradle.kts',
      ]) {
        expect(repo.read(gradle), isNot(contains('google-services')));
      }
      final pbxproj =
          repo.read('apps/main_app/ios/Runner.xcodeproj/project.pbxproj');
      expect(pbxproj, isNot(contains('GoogleService-Info.plist')));
      expect('{'.allMatches(pbxproj).length, '}'.allMatches(pbxproj).length);
      expect('('.allMatches(pbxproj).length, ')'.allMatches(pbxproj).length);
    });

    test(
        'with Firebase later everything stays, placeholders are written and the commands are printed',
        () {
      final report = SetupRunner(repo)
          .run(answers(firebase: FirebaseMode.later), force: false);
      expect(repo.exists('packages/core/core_firebase/pubspec.yaml'), isTrue);
      expect(repo.read(pubspec), contains('core_firebase'));
      expect(repo.read(injection), contains('FirebaseInitializer'));
      expect(repo.read('apps/main_app/android/app/build.gradle.kts'),
          contains('google-services'));
      expect(repo.read('apps/main_app/ios/Runner.xcodeproj/project.pbxproj'),
          contains('GoogleService-Info.plist'));
      final commands =
          report.nextSteps.where((s) => s.contains('flutterfire configure'));
      expect(commands, hasLength(3));
      expect(
          commands.first,
          contains(
              'packages/core/core_firebase/lib/src/firebase_options_development.dart'));
      for (final flavor in ['development', 'staging', 'production']) {
        expect(
            repo.exists(
                'packages/core/core_firebase/lib/src/firebase_options_$flavor.dart'),
            isTrue);
        expect(
            repo.exists(
                'apps/main_app/android/app/src/$flavor/google-services.json'),
            isTrue);
        expect(
            repo.exists(
                'apps/main_app/ios/config/$flavor/GoogleService-Info.plist'),
            isTrue);
      }
      expect(repo.read('apps/main_app/configs/development.json'),
          contains('"FIREBASE_ENABLED": false'));
    });
  });

  test('login identifier rewrites the AuthConfig default', () {
    SetupRunner(repo)
        .run(answers(login: LoginIdentifierKind.username), force: false);
    expect(repo.read('packages/features/auth/lib/src/config/auth_config.dart'),
        contains('identifier = LoginIdentifier.username;'));
  });

  test('email is the template default and stays unchanged', () {
    final report = SetupRunner(repo)
        .run(answers(login: LoginIdentifierKind.email), force: false);
    expect(repo.read('packages/features/auth/lib/src/config/auth_config.dart'),
        contains('identifier = LoginIdentifier.email;'));
    expect(report.changes.any((c) => c.contains('Login identifier: email')),
        isTrue);
  });

  test('iOS identity goes to AppConfig.xcconfig and the project is untouched',
      () {
    final pbxproj = 'apps/main_app/ios/Runner.xcodeproj/project.pbxproj';
    final before = repo.read(pbxproj);
    SetupRunner(repo).run(answers(firebase: FirebaseMode.later), force: false);
    final config = repo.read('apps/main_app/ios/Flutter/AppConfig.xcconfig');
    expect(config, contains('APP_BUNDLE_ID = com.acme.acmeops'));
    expect(config, contains('APP_NAME = Acme Ops'));
    expect(repo.read(pbxproj), before);
    expect(before, contains(r'"$(APP_BUNDLE_ID).dev"'));
  });

  test('refuses to run twice unless forced', () {
    SetupRunner(repo).run(answers(), force: false);
    expect(() => SetupRunner(repo).run(answers(), force: false),
        throwsA(isA<AlreadyCustomizedException>()));
  });

  test('files outside the project are not touched', () {
    final marker = File(p.join(dir.path, 'docs', 'keep.md'))
      ..createSync(recursive: true);
    marker.writeAsStringSync('Super App stays in docs notes');
    SetupRunner(repo).run(answers(), force: false);
    expect(marker.readAsStringSync(), isNotEmpty);
  });
}
