import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:auth/src/presentation/routes/auth_routes.dart';
import 'package:auth/src/di/injection.dart';
import 'package:auth/l10n/auth_localizations.dart';

class AuthModule implements FeatureModule {
  AuthModule();

  @override
  List<RouteBase> get routes => AuthRoutes.routes;

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => [
        AuthLocalizations.delegate,
      ];

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    final storage = GetIt.instance<AppStorage>();
    final bool loggedIn = storage.accessToken.isNotEmpty;
    final bool onLoginPage = state.matchedLocation == AuthRoutes.login;
    final bool onOnboardingPage = state.matchedLocation == AuthRoutes.onboarding;

    if (!loggedIn) {
      if (!storage.hasSeenOnboarding) {
        if (!onOnboardingPage) {
          return AuthRoutes.onboarding;
        }
      } else {
        if (!onLoginPage && !onOnboardingPage) {
          return AuthRoutes.login;
        }
      }
    }
    return null;
  }

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {
    initAuthModule(getIt, environment: environment);
  }
}
