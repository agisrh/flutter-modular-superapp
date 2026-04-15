import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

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

@LazySingleton(as: AppLogger, env: ['production', 'staging'])
class ProductionLogger implements AppLogger {
  final bool _isCrashlyticsEnabled = AppEnv.features.isCrashlyticsEnabled;

  @override
  void log(String message) {
    // Standard print for logcat/console
    print('PRODUCTION LOG: $message');

    // Send as breadcrumb to Crashlytics if enabled
    if (_isCrashlyticsEnabled) {
      FirebaseCrashlytics.instance.log(message);
    }
  }

  @override
  void logError(dynamic error, [StackTrace? stackTrace]) {
    // Standard print for logcat/console
    print('PRODUCTION ERROR: $error');

    // Record error to Crashlytics if enabled
    if (_isCrashlyticsEnabled) {
      FirebaseCrashlytics.instance.recordError(error, stackTrace);
    }
  }
}
