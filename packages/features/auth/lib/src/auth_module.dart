import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:auth/src/presentation/routes/auth_routes.dart';
import 'package:auth/src/di/injection.dart';
import 'package:auth/l10n/auth_localizations.dart';

class AuthModule extends FeatureModule {
  /// [getIt] defaults to the global locator; tests pass their own instance.
  AuthModule({GetIt? getIt}) : _getIt = getIt ?? GetIt.instance;

  final GetIt _getIt;

  @override
  List<RouteBase> get routes => AuthRoutes.routes;

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => [
        AuthLocalizations.delegate,
      ];

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    final storage = _getIt<AppStorage>();
    final bool loggedIn = storage.accessToken.isNotEmpty;
    final bool onLoginPage = state.matchedLocation == AuthRoutes.login;
    final bool onForgotPasswordPage =
        state.matchedLocation == AuthRoutes.forgotPassword;
    if (!loggedIn) {
      if (!onLoginPage && !onForgotPasswordPage) {
        return AuthRoutes.login;
      }
    } else if (onLoginPage) {
      return AppRoutes.home;
    }
    return null;
  }

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {
    initAuthModule(getIt, environment: environment);
  }
}
