import 'answers.dart';
import 'repo.dart';
import 'steps/android.dart';
import 'steps/configs.dart';
import 'steps/envelope.dart';
import 'steps/firebase.dart';
import 'steps/ios.dart';
import 'steps/login_identifier.dart';
import 'steps/rename_package.dart';
import 'steps/step.dart';
import 'steps/ui_kit.dart';

class AlreadyCustomizedException implements Exception {
  const AlreadyCustomizedException(this.packageName);

  final String packageName;

  @override
  String toString() =>
      'This clone is already customized (package "$packageName"). The wizard only runs on a fresh template; use --force to run it anyway.';
}

/// Runs every step in a fixed order and returns what happened.
class SetupRunner {
  SetupRunner(this.repo, {List<SetupStep>? steps})
      : steps = steps ??
            const [
              RenamePackageStep(),
              AndroidStep(),
              IosStep(),
              UiKitStep(),
              EnvelopeStep(),
              LoginIdentifierStep(),
              FirebaseStep(),
              ConfigsStep(),
            ];

  final Repo repo;
  final List<SetupStep> steps;

  /// Name of the Dart package in `apps/main_app/pubspec.yaml`.
  String get currentPackage =>
      RegExp(r'^name:\s*(\S+)', multiLine: true)
          .firstMatch(repo.read('apps/main_app/pubspec.yaml'))
          ?.group(1) ??
      '';

  SetupReport run(SetupAnswers answers, {bool force = false}) {
    if (!force && currentPackage != RenamePackageStep.templatePackage) {
      throw AlreadyCustomizedException(currentPackage);
    }
    final report = SetupReport();
    for (final step in steps) {
      step.apply(repo, answers, report);
    }
    report.nextSteps.insertAll(0, [
      'dart run melos run setup   (bootstrap, code generation and doctor)',
      'dart run melos run dev     (or stg / prd)',
    ]);
    return report;
  }
}
