import 'dart:convert';

import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Either writes git-ignored placeholder Firebase files so the project builds without Firebase,
/// or lists the flutterfire commands that create the real ones.
class FirebaseStep implements SetupStep {
  const FirebaseStep();

  @override
  String get name => 'Firebase';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    a.firebase
        ? _explainFlutterfire(a, report)
        : _writePlaceholders(repo, a, report);
  }

  void _explainFlutterfire(SetupAnswers a, SetupReport report) {
    report.changes.add(
        'Firebase: enabled (FIREBASE_ENABLED is true in the run configs).');
    report.nextSteps.add(
        'Install the CLIs once: dart pub global activate flutterfire_cli, then firebase login.');
    for (final flavor in flavors) {
      final id = a.applicationIdFor(flavor);
      report.nextSteps.add(
        'flutterfire configure --project=<$flavor-firebase-project> '
        '--out=packages/core/core_api/lib/src/firebase/firebase_options_$flavor.dart '
        '--ios-bundle-id=$id --android-package-name=$id '
        '--ios-out=apps/main_app/ios/config/$flavor/GoogleService-Info.plist '
        '--android-out=apps/main_app/android/app/src/$flavor/google-services.json',
      );
    }
  }

  void _writePlaceholders(Repo repo, SetupAnswers a, SetupReport report) {
    for (final flavor in flavors) {
      final id = a.applicationIdFor(flavor);
      repo.write('apps/main_app/android/app/src/$flavor/google-services.json',
          _androidJson(id));
      repo.write('apps/main_app/ios/config/$flavor/GoogleService-Info.plist',
          _iosPlist(id));
      repo.write(
          'packages/core/core_api/lib/src/firebase/firebase_options_$flavor.dart',
          _dartOptions);
    }
    report.changes.add(
        'Firebase: disabled. Wrote git-ignored placeholder files for the three flavors so the project builds.');
    report.warnings.add(
        'Firebase: the placeholders contain no real keys. Run flutterfire configure and set FIREBASE_ENABLED to true to enable it.');
  }

  static String _androidJson(String applicationId) =>
      '${const JsonEncoder.withIndent('  ').convert({
            'project_info': {
              'project_number': '000000000000',
              'project_id': 'placeholder',
              'storage_bucket': 'placeholder.appspot.com',
            },
            'client': [
              {
                'client_info': {
                  'mobilesdk_app_id': '1:000000000000:android:0000000000000000',
                  'android_client_info': {'package_name': applicationId},
                },
                'oauth_client': [],
                'api_key': [
                  {'current_key': 'placeholder'},
                ],
                'services': {
                  'appinvite_service': {'other_platform_oauth_client': []},
                },
              },
            ],
            'configuration_version': '1',
          })}\n';

  static String _iosPlist(String bundleId) =>
      '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>API_KEY</key><string>placeholder</string>
  <key>GCM_SENDER_ID</key><string>000000000000</string>
  <key>BUNDLE_ID</key><string>$bundleId</string>
  <key>PROJECT_ID</key><string>placeholder</string>
  <key>GOOGLE_APP_ID</key><string>1:000000000000:ios:0000000000000000</string>
</dict>
</plist>
''';

  static const _dartOptions =
      '''import 'package:firebase_core/firebase_core.dart';

/// Placeholder written by the install wizard; replace it with `flutterfire configure`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => const FirebaseOptions(
        apiKey: 'placeholder',
        appId: 'placeholder',
        messagingSenderId: 'placeholder',
        projectId: 'placeholder',
      );
}
''';
}
