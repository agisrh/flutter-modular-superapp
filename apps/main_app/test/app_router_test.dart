import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:superapp/routes/app_router.dart';

class _FakeAppStorage implements AppStorage {
  _FakeAppStorage(this._token);

  final String _token;

  @override
  String get accessToken => _token;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeModule extends FeatureModule {
  _FakeModule(this.path);

  final String path;

  @override
  List<RouteBase> get routes => [
    GoRoute(path: path, builder: (_, __) => Text(path)),
  ];

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates =>
      const [];

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {}
}

Future<String> _landingPath(
  WidgetTester tester, {
  required String token,
}) async {
  GetIt.instance.registerSingleton<AppStorage>(_FakeAppStorage(token));
  final router = AppRouter.buildRouter([
    _FakeModule('/login'),
    _FakeModule(AppRoutes.home),
    _FakeModule('/extra'),
  ]);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router.routerDelegate.currentConfiguration.uri.path;
}

void main() {
  tearDown(() => GetIt.instance.reset());

  testWidgets(
    'logged in: root lands on home even when another module is last',
    (tester) async {
      expect(await _landingPath(tester, token: 'token'), AppRoutes.home);
    },
  );

  testWidgets('logged out: root lands on the first module route', (
    tester,
  ) async {
    expect(await _landingPath(tester, token: ''), '/login');
  });
}
