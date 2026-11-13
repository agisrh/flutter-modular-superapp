import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';

class _Recorder implements CrashReporter {
  final logs = <String>[];
  final errors = <Object>[];

  @override
  void log(String message) => logs.add(message);

  @override
  void recordError(Object error, StackTrace? stackTrace) => errors.add(error);
}

void main() {
  tearDown(CrashReporters.reset);

  test('the default reporter ignores everything', () {
    expect(CrashReporters.current, isA<NoCrashReporter>());
    expect(() => ProductionLogger().log('hello'), returnsNormally);
    expect(() => ProductionLogger().logError('boom'), returnsNormally);
  });

  test(
      'ProductionLogger forwards breadcrumbs and errors to the installed reporter',
      () {
    final reporter = _Recorder();
    CrashReporters.use(reporter);

    ProductionLogger()
      ..log('opened login')
      ..logError('boom', StackTrace.empty);

    expect(reporter.logs, ['opened login']);
    expect(reporter.errors, ['boom']);
  });

  test('reset restores the no-op reporter', () {
    CrashReporters.use(_Recorder());
    CrashReporters.reset();
    expect(CrashReporters.current, isA<NoCrashReporter>());
  });
}
