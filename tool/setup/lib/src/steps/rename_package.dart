import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Renames the Dart package, the root widget and the display name of the app shell.
class RenamePackageStep implements SetupStep {
  const RenamePackageStep();

  static const templatePackage = 'superapp';
  static const templateClass = 'SuperApp';
  static const templateName = 'Super App';

  @override
  String get name => 'Rename the app';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    repo.replace('apps/main_app/pubspec.yaml', [
      ('name: $templatePackage\n', 'name: ${a.packageName}\n'),
      (
        'description: "$templateName shell."',
        'description: "${a.appName} shell."'
      ),
    ]);
    repo.replace('melos.yaml',
        [('name: $templatePackage\n', 'name: ${a.packageName}\n')]);
    repo.replace('pubspec.yaml', [
      ('name: ${templatePackage}_workspace', 'name: ${a.packageName}_workspace')
    ]);

    var touched = 0;
    for (final dir in const ['apps/main_app/lib', 'apps/main_app/test']) {
      for (final file in repo.files(dir, const {'.dart'})) {
        final changed = repo.replace(file, [
          ('package:$templatePackage/', 'package:${a.packageName}/'),
          (templateClass, a.className),
          (templateName, a.appName),
        ]);
        if (changed) touched++;
      }
    }
    for (final doc in const ['README.md', 'AGENTS.md']) {
      repo.replace(doc, [
        (templateName, a.appName),
        ('super-app', a.packageName.replaceAll('_', '-'))
      ]);
    }
    report.changes.add(
        'Renamed the package to ${a.packageName} and the root widget to ${a.className} ($touched Dart files).');
  }
}
