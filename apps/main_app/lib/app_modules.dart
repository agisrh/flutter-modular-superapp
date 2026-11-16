import 'package:auth/auth.dart';
import 'package:core_config/core_config.dart';
import 'package:home/home.dart';

// feature-registry:imports begin
// feature-registry:imports end

/// The single source of truth for which features are active in this app.
///
/// ⚠️ ORDER MATTERS — redirect logic is checked top-to-bottom.
/// Core modules should be first, then feature modules.
List<FeatureModule> buildAppModules() {
  return [
    AuthModule(), // Auth feature: routes, redirect, translations
    HomeModule(), // Home feature: dashboard routes & translations
    // feature-registry:modules begin
    // feature-registry:modules end
  ];
}
