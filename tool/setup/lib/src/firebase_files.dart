import 'dart:convert';

import 'answers.dart';

/// Where the Firebase config files live and how flutterfire writes them.
abstract final class FirebaseFiles {
  static String dartOptions(String flavor) =>
      'packages/core/core_firebase/lib/src/firebase_options_$flavor.dart';

  static String androidConfig(String flavor) =>
      'apps/main_app/android/app/src/$flavor/google-services.json';

  static String iosConfig(String flavor) =>
      'apps/main_app/ios/config/$flavor/GoogleService-Info.plist';

  /// Arguments for `flutterfire configure` that register the flavor's apps in [project].
  static List<String> flutterfireArgs(
      SetupAnswers a, String flavor, String project) {
    final id = a.applicationIdFor(flavor);
    return [
      'configure',
      '--project=$project',
      '--platforms=android,ios',
      '--out=${dartOptions(flavor)}',
      '--ios-bundle-id=$id',
      '--android-package-name=$id',
      '--ios-out=${iosConfig(flavor)}',
      '--android-out=${androidConfig(flavor)}',
      '--yes',
    ];
  }

  /// The same command as one line, for the report.
  static String commandLine(SetupAnswers a, String flavor, String project) =>
      'flutterfire ${flutterfireArgs(a, flavor, project).join(' ')}';

  /// Placeholders hold no keys. They let the project build until the real files exist.
  static String androidPlaceholder(String applicationId) =>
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

  static String iosPlaceholder(String bundleId) =>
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

  static const dartPlaceholder =
      '''import 'package:firebase_core/firebase_core.dart';

/// Placeholder written by the install wizard; `flutterfire configure` replaces it.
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
