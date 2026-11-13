import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Writes the Android application id and app name; Gradle reads them from `app-config.properties`.
class AndroidStep implements SetupStep {
  const AndroidStep();

  static const propertiesPath = 'apps/main_app/android/app-config.properties';

  @override
  String get name => 'Android application id';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    repo.write(propertiesPath,
        'applicationId=${a.applicationId}\nappName=${a.appName}\n');
    report.changes.add(
        'Android: applicationId ${a.applicationId} (.dev and .stg for the other flavors), app name "${a.appName}".');
    report.warnings.add(
      'Android: the Gradle namespace and the Kotlin package stay com.example.superapp on purpose (they are internal and do not '
      'have to match the application id).',
    );
  }
}
