import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:core_config/core_config.dart';
import 'package:core_ui/l10n/core_localizations.dart';

class CoreUIModule implements FeatureModule {
  @override
  List<RouteBase> get routes => [];

  @override
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates => [
        CoreLocalizations.delegate,
      ];

  @override
  String? redirect(BuildContext context, GoRouterState state) => null;

  @override
  void registerDependencies(GetIt getIt, {String? environment}) {
    // No specific dependencies for core_ui
  }
}
