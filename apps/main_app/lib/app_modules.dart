import 'package:auth/auth.dart';
import 'package:core_ui/core_ui.dart';
import 'package:core_config/core_config.dart';
import 'package:home/home.dart';

/// The single source of truth for which features are active in this app.
///
/// ⚠️ ORDER MATTERS — redirect logic is checked top-to-bottom.
/// Core modules should be first, then feature modules.
List<FeatureModule> buildAppModules() {
  return [
    CoreUIModule(), // Common translations (Save, Cancel, Error, etc.)
    AuthModule(),   // Auth feature: routes, redirect, translations
    HomeModule(),   // Home feature: routes, translations
  ];
}
