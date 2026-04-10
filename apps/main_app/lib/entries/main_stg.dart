import 'package:superapp/app.dart';
import 'package:flutter/material.dart';
import 'package:core_config/core_config.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const AppConfig(
      flavor: Flavor.staging,
      appName: 'SuperApp Staging',
      debugTag: true,
      child: SuperApp(),
    ),
  );
}
