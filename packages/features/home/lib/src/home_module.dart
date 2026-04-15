import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_config/core_config.dart';
import 'package:home/l10n/home_localizations.dart';
import 'package:home/src/presentation/routes/home_routes.dart';

/// [HomeModule] is the self-contained entry point for the home feature.
///
/// It defines routes and any redirect logic for the home feature.
/// Since home has no DI dependencies of its own yet, registerDependencies is a no-op.
class HomeModule implements FeatureModule {
  @override
  List<RouteBase> get routes => HomeRoutes.routes;

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => [
        HomeLocalizations.delegate,
      ];

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    // Home has no redirect logic of its own.
    return null;
  }

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {
    // Home currently has no services to register.
  }
}
