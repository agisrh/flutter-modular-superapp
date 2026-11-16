import '../answers.dart';
import '../repo.dart';
import 'step.dart';

/// Sets what the login form asks for (and the field name in the login request body).
class LoginIdentifierStep implements SetupStep {
  const LoginIdentifierStep();

  static const config =
      'packages/features/auth/lib/src/config/auth_config.dart';

  @override
  String get name => 'Login identifier';

  @override
  void apply(Repo repo, SetupAnswers a, SetupReport report) {
    final wanted = 'LoginIdentifier.${a.loginIdentifier.name}';
    final text = repo.read(config);
    if (text.contains('identifier = $wanted;')) {
      report.changes
          .add('Login identifier: ${a.loginIdentifier.name}, unchanged.');
      return;
    }
    final current = RegExp(r'identifier = LoginIdentifier\.\w+;')
        .firstMatch(text)
        ?.group(0);
    if (current == null ||
        !repo.replace(config, [(current, 'identifier = $wanted;')])) {
      report.warnings.add(
          'Login identifier: could not find the default in auth_config.dart; set AuthConfig.identifier by hand.');
      return;
    }
    report.changes.add(
        'Login identifier: ${a.loginIdentifier.name} (request field "${a.loginIdentifier.name}").');
    report.nextSteps.add(
        'Check that the login endpoint reads "${a.loginIdentifier.name}" in its request body.');
  }
}
