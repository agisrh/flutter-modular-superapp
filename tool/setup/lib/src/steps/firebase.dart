import 'dart:convert';

import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Either removes the `core_firebase` package (and the lines that use it), or lists the flutterfire
/// commands that create the real Firebase files.
///
/// Without Firebase the Android and iOS projects still look for the per-flavor config files, so
/// git-ignored placeholders are written for them. They hold no keys.
class FirebaseStep implements SetupStep {
  const FirebaseStep();

  @override
  String get name => 'Firebase';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    a.firebase
        ? _explainFlutterfire(a, report)
        : _removeFirebase(repo, a, report);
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
        '--out=packages/core/core_firebase/lib/src/firebase_options_$flavor.dart '
        '--ios-bundle-id=$id --android-package-name=$id '
        '--ios-out=apps/main_app/ios/config/$flavor/GoogleService-Info.plist '
        '--android-out=apps/main_app/android/app/src/$flavor/google-services.json',
      );
    }
  }

  static const package = 'packages/core/core_firebase';
  static const pubspec = 'apps/main_app/pubspec.yaml';
  static const injection = 'apps/main_app/lib/di/injection.dart';

  void _removeFirebase(Repo repo, SetupAnswers a, SetupReport report) {
    final unwired = _unwire(repo);
    if (!unwired) {
      report.warnings.add(
          'Firebase: the firebase: markers were not found in pubspec.yaml or injection.dart; remove core_firebase by hand.');
      return;
    }
    repo.delete(package);
    for (final flavor in flavors) {
      final id = a.applicationIdFor(flavor);
      repo.write('apps/main_app/android/app/src/$flavor/google-services.json',
          _androidJson(id));
      repo.write('apps/main_app/ios/config/$flavor/GoogleService-Info.plist',
          _iosPlist(id));
    }
    report.changes.add(
        'Firebase: removed the core_firebase package. Wrote git-ignored placeholder config files for Android and iOS, which still look for them.');
    report.nextSteps.add(
        'Run dart run melos bootstrap again so the removed package is dropped from the workspace.');
  }

  /// Removes the marked pubspec dependency and the marked init lines. Returns false when a marker is missing.
  bool _unwire(Repo repo) {
    if (!repo.exists(pubspec) || !repo.exists(injection)) return false;
    final deps = _stripBlock(repo.read(pubspec), 'firebase:deps');
    final init = _stripBlock(repo.read(injection), 'firebase:init');
    if (deps == null || init == null) return false;
    repo.write(pubspec, deps);
    repo.write(
      injection,
      init
          .split('\n')
          .where((l) => !l.contains('// firebase:import'))
          .join('\n'),
    );
    return true;
  }

  /// Drops the lines from `<name> begin` to `<name> end`, both included.
  String? _stripBlock(String text, String name) {
    final lines = text.split('\n');
    final begin = lines.indexWhere((l) => l.contains('$name begin'));
    final end = lines.indexWhere((l) => l.contains('$name end'));
    if (begin < 0 || end < begin) return null;
    return [...lines.take(begin), ...lines.skip(end + 1)].join('\n');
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
}
