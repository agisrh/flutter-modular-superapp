import 'package:injectable/injectable.dart';

abstract class AppLogger {
  void log(String message);
}

@LazySingleton(as: AppLogger, env: ['development'])
class DebugLogger implements AppLogger {
  @override
  void log(String message) {
    print('DEBUG LOG: $message');
  }
}

@LazySingleton(as: AppLogger, env: ['production', 'staging'])
class ProductionLogger implements AppLogger {
  @override
  void log(String message) {
    // In production, we might use Firebase Crashlytics or similar
    print('PRODUCTION LOG: $message');
  }
}
