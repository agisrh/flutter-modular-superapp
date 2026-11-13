import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Updates the bundle ids and display names written in the Xcode project.
class IosStep implements SetupStep {
  const IosStep();

  static const pbxproj = 'apps/main_app/ios/Runner.xcodeproj/project.pbxproj';
  static const templateId = 'com.example.superapp';

  @override
  String get name => 'iOS bundle ids';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    final changed = repo.replace(pbxproj, [
      (templateId, a.applicationId),
      ('APP_DISPLAY_NAME = "Super App', 'APP_DISPLAY_NAME = "${a.appName}'),
    ]);
    if (!changed) {
      report.warnings.add(
          'iOS: the Xcode project was not found or already customized; set the bundle ids by hand.');
      return;
    }
    report.changes.add(
        'iOS: bundle id ${a.applicationId} (.dev and .stg for the other flavors) and the display names.');
    report.warnings.add(
        'iOS: set your Apple development team in Xcode (Signing & Capabilities); the template leaves it empty.');
    report.warnings.add(
        'iOS: this change was made by text replacement and is not tested in Xcode; open the project once and check the three schemes.');
  }
}
