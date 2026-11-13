import 'package:core_api/core_api.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Sends breadcrumbs and non-fatal errors to Firebase Crashlytics.
class CrashlyticsReporter implements CrashReporter {
  const CrashlyticsReporter();

  @override
  void log(String message) => FirebaseCrashlytics.instance.log(message);

  @override
  void recordError(Object error, StackTrace? stackTrace) =>
      FirebaseCrashlytics.instance.recordError(error, stackTrace);
}
