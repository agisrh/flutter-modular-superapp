import 'package:flutter/material.dart';
import 'package:core_config/core_config.dart';
import '../app.dart';
import '../di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize DI
  await configureDependencies();

  runApp(
    const AppConfig(
      appName: 'SuperApp Staging',
      flavor: Flavor.staging,
      debugTag: true,
      child: SuperApp(),
    ),
  );
}
