import 'dart:convert';

import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Writes the git-ignored run configuration of each flavor.
class ConfigsStep implements SetupStep {
  const ConfigsStep();

  static const _short = {
    'development': 'dev',
    'staging': 'stg',
    'production': 'prd'
  };

  @override
  String get name => 'Run configs';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    for (final flavor in flavors) {
      final config = {
        'FLAVOR': flavor,
        'FIREBASE_ENABLED': a.firebase,
        'BASE_URL': a.baseUrls[flavor],
        'LOCAL_STORAGE': '${a.packageName}_${_short[flavor]}_box',
        'DEMO_MODE': a.demoMode && flavor == 'development',
        'CRASHLYTICS_ENABLED': a.firebase && flavor == 'production',
      };
      repo.write('apps/main_app/configs/$flavor.json',
          '${const JsonEncoder.withIndent('  ').convert(config)}\n');
    }
    report.changes.add(
        'Run configs: apps/main_app/configs/{development,staging,production}.json (git-ignored).');
    if (a.demoMode) {
      report.nextSteps.add(
          'Demo mode is on for the development flavor: it answers API calls from in-app fixtures.');
    }
  }
}
