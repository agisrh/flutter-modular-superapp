import 'package:auth/auth.dart';
import 'package:core_config/core_config.dart';
import 'package:home/home.dart';
import 'package:ess/ess.dart';
import 'package:dashboard/dashboard.dart';

/// The single source of truth for which features are active in this app.
///
/// ⚠️ ORDER MATTERS — redirect logic is checked top-to-bottom.
/// Core modules should be first, then feature modules.
List<FeatureModule> buildAppModules() {
  return [
    AuthModule(),   // Auth feature: routes, redirect, translations
    HomeModule(),   // Home feature: routes, translations
    EssModule(),    // ESS feature: routes
    DashboardModule(), // Dashboard feature: routes
  ];
}
