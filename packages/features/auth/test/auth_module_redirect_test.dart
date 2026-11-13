import 'package:auth/auth.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/auth_mocks.dart';

class _FakeBuildContext extends Fake implements BuildContext {}

class _MockGoRouterState extends Mock implements GoRouterState {}

void main() {
  late MockAppStorage storage;
  late AuthModule module;
  late _FakeBuildContext context;
  late GetIt getIt;

  String? redirectAt(String location) {
    final state = _MockGoRouterState();
    when(() => state.matchedLocation).thenReturn(location);
    return module.redirect(context, state);
  }

  setUp(() {
    storage = MockAppStorage();
    getIt = GetIt.asNewInstance()..registerSingleton<AppStorage>(storage);
    module = AuthModule(getIt: getIt);
    context = _FakeBuildContext();
  });

  group('AuthModule.redirect when logged out', () {
    setUp(() => when(() => storage.accessToken).thenReturn(''));

    test('sends protected routes to login', () {
      expect(redirectAt(AppRoutes.home), AuthRoutes.login);
    });

    test('keeps login and forgot-password reachable', () {
      expect(redirectAt(AuthRoutes.login), isNull);
      expect(redirectAt(AuthRoutes.forgotPassword), isNull);
    });
  });

  group('AuthModule.redirect when logged in', () {
    setUp(() => when(() => storage.accessToken).thenReturn('token'));

    test('sends the login page to home', () {
      expect(redirectAt(AuthRoutes.login), AppRoutes.home);
    });

    test('leaves other routes alone', () {
      expect(redirectAt(AppRoutes.home), isNull);
    });
  });
}
