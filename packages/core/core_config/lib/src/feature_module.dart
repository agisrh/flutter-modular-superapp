import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A contract that every feature module must implement.
///
/// By implementing [FeatureModule], a feature becomes fully self-contained.
/// The [main_app] only needs to maintain a single list of [FeatureModule]s.
/// To remove a feature: delete it from that list and from `pubspec.yaml`.
abstract class FeatureModule {
  /// The list of routes contributed by this feature.
  List<RouteBase> get routes;

  /// Optional localization delegates provided by this feature.
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates;

  /// Optional redirect logic owned by this feature.
  ///
  /// Return a path string to redirect, or `null` to let the next module decide.
  String? redirect(BuildContext context, GoRouterState state);

  /// Register this feature's dependencies into the service locator.
  void registerDependencies(GetIt getIt, {String? environment});
}
