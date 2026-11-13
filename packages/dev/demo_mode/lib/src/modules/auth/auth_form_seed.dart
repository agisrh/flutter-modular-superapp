import 'package:demo_mode/src/core/demo_scenarios.dart';

/// Form autofill values and test account presets for the Auth module.
abstract final class AuthFormSeed {
  /// Primary demo account (its username) autofilled into the login form.
  static const String identifier = 'demo';

  /// Demo user password autofilled into the login form.
  static const String password = 'demo1234';

  /// Supported demo user profiles keyed by username.
  static const Map<String, Map<String, dynamic>> profiles = {
    identifier: {
      'id': 'usr-demo',
      'username': identifier,
      'fullName': 'Budi Santoso',
      'email': 'budi.santoso@example.test',
      'role': 'USER',
      'branchCode': 'MAIN',
      'branchName': 'Main Branch',
      'avatarUrl': null,
    },
    DemoScenarios.emptyModulesIdentifier: {
      'id': 'usr-demo-empty',
      'username': DemoScenarios.emptyModulesIdentifier,
      'fullName': 'Demo User',
      'email': 'andi.pratama@example.test',
      'role': 'USER',
      'branchCode': 'MAIN',
      'branchName': 'Main Branch',
      'avatarUrl': null,
    },
    DemoScenarios.errorModulesIdentifier: {
      'id': 'usr-demo-error',
      'username': DemoScenarios.errorModulesIdentifier,
      'fullName': 'Demo Error User',
      'email': 'rina.wijaya@example.test',
      'role': 'USER',
      'branchCode': 'SECOND',
      'branchName': 'Second Branch',
      'avatarUrl': null,
    },
  };

  /// Returns the account key for a typed username or email, or null when unknown.
  static String? accountFor(String identifier) {
    final typed = identifier.trim().toLowerCase();
    for (final entry in profiles.entries) {
      if (entry.key == typed || entry.value['email'] == typed) return entry.key;
    }
    return null;
  }

  /// Returns whether [identifier] (username or email) exists in the demo user directory.
  static bool isKnownAccount(String identifier) =>
      accountFor(identifier) != null;

  /// Returns the profile map for the account behind [identifier], defaulting to the primary one.
  static Map<String, dynamic> profileFor(String identifier) {
    return Map<String, dynamic>.from(
      profiles[accountFor(identifier)] ?? profiles[AuthFormSeed.identifier]!,
    );
  }

  /// The primary account's login identifier for the given kind.
  static String primaryIdentifier({required bool email}) =>
      email ? profiles[identifier]!['email'] as String : identifier;
}
