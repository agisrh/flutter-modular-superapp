import 'package:injectable/injectable.dart';

import 'crash_reporter.dart';

abstract class AppLogger {
  void log(String message);
  void logError(dynamic error, [StackTrace? stackTrace]);
}

@LazySingleton(as: AppLogger, env: ['development'])
class DebugLogger implements AppLogger {
  @override
  void log(String message) {
    print('DEBUG LOG: $message');
  }

  @override
  void logError(dynamic error, [StackTrace? stackTrace]) {
    print('DEBUG ERROR: $error');
    if (stackTrace != null) print(stackTrace);
  }
}

/// Used by the staging and production flavors; staging behaves like production.
@LazySingleton(as: AppLogger, env: ['production', 'staging'])
class ProductionLogger implements AppLogger {
  @override
  void log(String message) {
    // Standard print for logcat/console
    print('PRODUCTION LOG: $message');

    // Breadcrumb for the installed crash reporter (none by default)
    CrashReporters.current.log(message);
  }

  @override
  void logError(dynamic error, [StackTrace? stackTrace]) {
    // Standard print for logcat/console
    print('PRODUCTION ERROR: $error');

    CrashReporters.current.recordError(error, stackTrace);
  }
}
