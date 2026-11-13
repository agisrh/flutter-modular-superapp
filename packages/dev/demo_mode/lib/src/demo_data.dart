import 'package:demo_mode/src/modules/auth/auth_form_seed.dart';

/// Backwards-compatible form autofill entrypoint for features (such as `auth`)
/// that prefill inputs when demo mode is enabled.
///
/// Dummy API response fixtures live as `.json` reference files under
/// `fixtures/json/<module>/` paired with compile-time Dart constants
/// (`<module>_json_fixtures.dart`) so production builds carry 0 mock assets.
abstract final class DemoData {
  /// Default login identifier autofilled into the login form.
  static const String identifier = AuthFormSeed.identifier;

  /// Default password autofilled into the login form.
  static const String password = AuthFormSeed.password;
}
