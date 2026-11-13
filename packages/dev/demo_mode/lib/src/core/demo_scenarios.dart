/// Shared demo login identifier constants used to trigger demo test scenarios.
abstract final class DemoScenarios {
  /// Demo account with zero assigned modules (verifies empty/`noModule` state).
  static const String emptyModulesIdentifier = 'demo-empty';

  /// Demo account triggering a 500 module load failure (verifies error/retry state).
  static const String errorModulesIdentifier = 'demo-error';
}
