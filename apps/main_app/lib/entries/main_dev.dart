import 'package:superapp/app.dart';
import 'package:flutter/material.dart';
import 'package:superapp/app_modules.dart';
import 'package:superapp/di/injection.dart';
import 'package:core_config/core_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Build the list of active feature modules for this app
  final modules = buildAppModules();

  // Initialize DI for core + all feature modules
  await configureDependencies(modules);

  runApp(
    AppConfig(
      appName: 'SuperApp Dev',
      flavor: Flavor.development,
      debugTag: true,
      child: SuperApp(modules: modules),
    ),
  );
}
