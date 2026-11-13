/// Receives breadcrumbs and non-fatal errors from the app logger.
///
/// `core_api` only knows this interface. A crash reporting package installs its own
/// implementation with [CrashReporters.use]; without one, nothing is reported.
abstract class CrashReporter {
  void log(String message);

  void recordError(Object error, StackTrace? stackTrace);
}

/// The default reporter: does nothing.
class NoCrashReporter implements CrashReporter {
  const NoCrashReporter();

  @override
  void log(String message) {}

  @override
  void recordError(Object error, StackTrace? stackTrace) {}
}

/// Holds the active [CrashReporter].
abstract final class CrashReporters {
  static CrashReporter _current = const NoCrashReporter();

  static CrashReporter get current => _current;

  static void use(CrashReporter reporter) => _current = reporter;

  /// Restores the default; for tests.
  static void reset() => _current = const NoCrashReporter();
}
