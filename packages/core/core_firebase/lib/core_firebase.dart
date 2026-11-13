/// Firebase setup: initialization, push notifications and crash reporting.
///
/// This is the only package that depends on Firebase. Remove it, and the lines marked
/// `firebase:` in `apps/main_app/lib/di/injection.dart` and `apps/main_app/pubspec.yaml`, to build the app without
/// Firebase.
library core_firebase;

export 'src/crashlytics_reporter.dart';
export 'src/firebase_initializer.dart';
export 'src/notification_service.dart';
