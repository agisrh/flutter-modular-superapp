import 'package:demo_mode/src/core/demo_scenarios.dart';

/// Form autofill values and test account presets for the Auth module.
abstract final class AuthFormSeed {
  /// Primary demo username autofilled into the login form.
  static const String username = 'demo';

  /// Demo user password autofilled into the login form.
  static const String password = 'demo1234';

  /// Supported demo user profiles keyed by username.
  static const Map<String, Map<String, dynamic>> profiles = {
    username: {
      'id': 'usr-demo',
      'username': username,
      'fullName': 'Budi Santoso',
      'email': 'budi.santoso@example.test',
      'role': 'USER',
      'branchCode': 'MAIN',
      'branchName': 'Main Branch',
      'avatarUrl': null,
    },
    DemoScenarios.emptyModulesUsername: {
      'id': 'usr-demo-empty',
      'username': DemoScenarios.emptyModulesUsername,
      'fullName': 'Demo User',
      'email': 'andi.pratama@example.test',
      'role': 'USER',
      'branchCode': 'MAIN',
      'branchName': 'Main Branch',
      'avatarUrl': null,
    },
    DemoScenarios.errorModulesUsername: {
      'id': 'usr-demo-error',
      'username': DemoScenarios.errorModulesUsername,
      'fullName': 'Demo Error User',
      'email': 'rina.wijaya@example.test',
      'role': 'USER',
      'branchCode': 'SECOND',
      'branchName': 'Second Branch',
      'avatarUrl': null,
    },
  };

  /// Returns whether [username] exists in the demo user directory.
  static bool isKnownAccount(String username) {
    return profiles.containsKey(username.trim());
  }

  /// Returns the profile map for [username], defaulting to [username]'s entry.
  static Map<String, dynamic> profileFor(String username) {
    return Map<String, dynamic>.from(
      profiles[username.trim()] ?? profiles[AuthFormSeed.username]!,
    );
  }
}
