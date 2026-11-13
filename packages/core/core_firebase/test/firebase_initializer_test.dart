import 'package:core_api/core_api.dart';
import 'package:core_firebase/core_firebase.dart';
import 'package:core_storage/core_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _Storage implements AppStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(CrashReporters.reset);

  test('init does nothing and installs no reporter while Firebase is disabled',
      () async {
    // FIREBASE_ENABLED is not defined in tests, so it defaults to false.
    await FirebaseInitializer.withStorage(_Storage()).init();
    expect(CrashReporters.current, isA<NoCrashReporter>());
  });

  test('CrashlyticsReporter is a CrashReporter', () {
    expect(const CrashlyticsReporter(), isA<CrashReporter>());
  });
}
