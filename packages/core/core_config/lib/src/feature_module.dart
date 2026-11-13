import 'package:core_config/src/api_service_spec.dart';
import 'package:core_config/src/feature_menu_entry.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// A contract that every feature module must implement.
///
/// By implementing [FeatureModule], a feature becomes fully self-contained.
/// The [main_app] only needs to maintain a single list of [FeatureModule]s.
/// To remove a feature: delete it from that list and from `pubspec.yaml`.
abstract class FeatureModule {
  const FeatureModule();

  /// The list of routes contributed by this feature.
  List<RouteBase> get routes;

  /// Optional localization delegates provided by this feature.
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates;

  /// Optional menu tile metadata exposed by this feature on the Home dashboard.
  ///
  /// Non-launcher features (such as Auth or Home itself) should return `null`.
  FeatureMenuEntry? get menuEntry => null;

  /// Optional API service specifications declared by this feature.
  ///
  /// Features that use the default primary API client should leave this empty.
  List<ApiServiceSpec> get apiServices => const [];

  /// Optional redirect logic owned by this feature.
  ///
  /// Return a path string to redirect, or `null` to let the next module decide.
  String? redirect(BuildContext context, GoRouterState state);

  /// Register this feature's dependencies into the service locator.
  void registerDependencies(GetIt getIt, {String? environment});
}
