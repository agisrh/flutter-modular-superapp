import 'login_identifier.dart';

/// Optional initial credentials supplied by the app shell (e.g. demo autofill)
/// so feature modules stay decoupled from `demo_mode`.
class AuthDemoCredentials {
  final String identifier;
  final String password;

  const AuthDemoCredentials({this.identifier = '', this.password = ''});
}

/// Shared runtime configuration for the auth feature.
class AuthConfig {
  /// What the login form asks for. Set before the login screen is built.
  LoginIdentifier identifier = LoginIdentifier.email;

  AuthDemoCredentials demoCredentials = const AuthDemoCredentials();
}
