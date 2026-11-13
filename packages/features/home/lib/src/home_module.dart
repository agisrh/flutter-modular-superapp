import 'package:core_config/core_config.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:home/l10n/home_localizations.dart';
import 'package:home/src/di/injection.dart';
import 'package:home/src/presentation/routes/home_routes.dart';

/// Feature module entry point for the Home dashboard.
class HomeModule extends FeatureModule {
  HomeModule();

  @override
  List<RouteBase> get routes => HomeRoutes.routes;

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => [
        HomeLocalizations.delegate,
      ];

  @override
  FeatureMenuEntry? get menuEntry => null;

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {
    initHomeModule(getIt, environment: environment);
  }
}
