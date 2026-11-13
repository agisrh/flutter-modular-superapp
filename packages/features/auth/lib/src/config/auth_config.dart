/// Optional initial credentials supplied by the app shell (e.g. demo autofill)
/// so feature modules stay decoupled from `demo_mode`.
class AuthDemoCredentials {
  final String username;
  final String password;

  const AuthDemoCredentials({this.username = '', this.password = ''});
}

/// Shared runtime configuration for the auth feature.
class AuthConfig {
  AuthDemoCredentials demoCredentials = const AuthDemoCredentials();
}
