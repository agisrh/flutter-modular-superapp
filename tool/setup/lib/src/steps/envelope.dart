import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Selects the API response envelope preset used by the app.
class EnvelopeStep implements SetupStep {
  const EnvelopeStep();

  static const injection = 'apps/main_app/lib/di/injection.dart';

  @override
  String get name => 'API envelope';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    if (a.envelope == EnvelopePreset.standard) {
      report.changes.add(
          'API envelope: standard ({success, code, message, data, errors, meta}), unchanged.');
      return;
    }
    final changed = repo.replace(injection, [
      (
        'ApiEnvelopes.use(const StandardEnvelope());',
        'ApiEnvelopes.use(const RawEnvelope());'
      ),
    ]);
    if (!changed) {
      report.warnings.add(
          'API envelope: could not find ApiEnvelopes.use in injection.dart; select RawEnvelope by hand.');
      return;
    }
    report.changes.add(
        'API envelope: raw (the body is the data, success by HTTP status).');
    report.nextSteps.add(
        'Check that your login and refresh responses match docs/guides/api-envelope-and-auth.md.');
  }
}
