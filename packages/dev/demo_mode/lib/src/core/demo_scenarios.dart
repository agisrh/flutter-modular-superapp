/// Shared demo username constants used to trigger demo test scenarios.
abstract final class DemoScenarios {
  /// Demo username with zero assigned modules (verifies empty/`noModule` state).
  static const String emptyModulesUsername = 'demo-empty';

  /// Demo username triggering a 500 module load failure (verifies error/retry state).
  static const String errorModulesUsername = 'demo-error';
}
