import 'package:core_api/core_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  AppLogger loggerFor(String environment) {
    final getIt = GetIt.asNewInstance();
    initCoreApiModule(getIt, environment: environment);
    return getIt<AppLogger>();
  }

  test('every flavor environment has an AppLogger', () {
    expect(loggerFor('development'), isA<DebugLogger>());
    expect(loggerFor('staging'), isA<ProductionLogger>());
    expect(loggerFor('production'), isA<ProductionLogger>());
  });
}
