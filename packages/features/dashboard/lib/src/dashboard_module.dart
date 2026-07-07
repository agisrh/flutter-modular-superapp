import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_config/core_config.dart';
import 'package:dashboard/src/presentation/routes/dashboard_routes.dart';

/// [DashboardModule] is the self-contained entry point for the Management Dashboard feature.
class DashboardModule implements FeatureModule {
  @override
  List<RouteBase> get routes => DashboardRoutes.routes;

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => [];

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    return null;
  }

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {
    // Register DI dependencies for Dashboard if any.
  }
}
