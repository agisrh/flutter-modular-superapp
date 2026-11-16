import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Keeps one UI kit in core_ui and removes the other one with its tests.
class UiKitStep implements SetupStep {
  const UiKitStep();

  static const _kit = 'packages/core/core_ui/lib/src/kit';
  static const _tests = 'packages/core/core_ui/test/kit';
  static const _pubspec = 'packages/core/core_ui/pubspec.yaml';

  @override
  String get name => 'UI kit';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    final keep = a.uiKit.name;
    final drop = a.uiKit == UiKit.tecta ? 'material' : 'tecta';
    final exportLine = "export '$keep/kit_$keep.dart';";

    repo.write('$_kit/kit.dart', '$exportLine\n');
    repo.delete('$_kit/$drop');
    repo.delete('$_tests/${drop}_kit_test.dart');
    repo.delete('$_tests/kit_contract_test.dart');
    if (a.uiKit == UiKit.material) {
      repo.replace(_pubspec, [('  tecta_ui: ^0.1.0\n', '')]);
      report.warnings.add(
        'UI kit: core_ui no longer depends on tecta_ui; run "dart run melos bootstrap" to refresh the lock file. '
        'tecta_inspector (the debug overlay and HTTP client) is unchanged.',
      );
    }
    report.changes.add(
        'UI kit: kept the $keep kit, removed the $drop kit and its tests.');
  }
}
