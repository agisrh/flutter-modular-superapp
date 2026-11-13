import 'package:superapp/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:superapp/app_modules.dart';
import 'package:superapp/di/injection.dart';
import 'package:superapp/observers/tc_bloc_observer.dart';
import 'package:core_config/core_config.dart';
import 'package:tecta_inspector/tecta_inspector.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Build the list of active feature modules for this app
  final modules = buildAppModules();

  // Initialize DI for core + all feature modules
  await configureDependencies(modules);

  TcInspector.initialize(enabled: true);
  Bloc.observer = TcBlocObserver();

  runApp(
    AppConfig(
      appName: 'Super App Staging',
      flavor: Flavor.staging,
      debugTag: true,
      child: SuperApp(modules: modules),
    ),
  );
}
