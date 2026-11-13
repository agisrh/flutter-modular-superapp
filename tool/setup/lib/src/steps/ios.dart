import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Writes the iOS app identity. The Xcode project reads it from `Flutter/AppConfig.xcconfig`.
class IosStep implements SetupStep {
  const IosStep();

  static const configPath = 'apps/main_app/ios/Flutter/AppConfig.xcconfig';

  @override
  String get name => 'iOS bundle id';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    if (!repo.exists(configPath)) {
      report.warnings.add(
          'iOS: $configPath was not found; set the bundle id and display name in the Xcode project by hand.');
      return;
    }
    repo.write(
        configPath,
        '''
// App identity for the Xcode project. The install wizard writes these two values;
// flavor suffixes (.dev, .stg) are added in the Xcode project.
APP_BUNDLE_ID = ${a.applicationId}
APP_NAME = ${a.appName}
'''
            .trimLeft());
    report.changes.add(
        'iOS: bundle id ${a.applicationId} (.dev and .stg for the other flavors) and the display name, in Flutter/AppConfig.xcconfig.');
    report.warnings.add(
        'iOS: set your Apple development team in Xcode (Signing & Capabilities); the template leaves it empty.');
    report.warnings.add(
        'iOS: open the project in Xcode once and check the three schemes.');
  }
}
