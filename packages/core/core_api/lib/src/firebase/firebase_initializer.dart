import 'dart:developer' as dev;
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:core_config/core_config.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:core_api/src/services/notification_service.dart';

import 'firebase_options_staging.dart' as stg_options;
import 'firebase_options_production.dart' as prd_options;
import 'firebase_options_development.dart' as dev_options;

@lazySingleton
class FirebaseInitializer {
  final _features = AppEnv.features;

  Future<void> init(GetIt serviceLocator) async {
    if (!_features.isFirebaseEnabled) {
      dev.log("Firebase is disabled via configuration", name: "FirebaseInitializer");
      return;
    }

    try {
      dev.log("Initializing Firebase for flavor: ${AppEnv.flavor.name}",
          name: "FirebaseInitializer");

      if (Firebase.apps.isEmpty) {
        FirebaseOptions options;
        switch (AppEnv.flavor) {
          case Flavor.development:
            options = dev_options.DefaultFirebaseOptions.currentPlatform;
            break;
          case Flavor.staging:
            options = stg_options.DefaultFirebaseOptions.currentPlatform;
            break;
          case Flavor.production:
            options = prd_options.DefaultFirebaseOptions.currentPlatform;
            break;
        }

        await Firebase.initializeApp(options: options);
      }

      dev.log("Firebase initialized successfully", name: "FirebaseInitializer");

      // Setup Messaging
      final notificationService = serviceLocator<NotificationService>();
      await notificationService.requestPermissions();
      await notificationService.getToken();
    } catch (e) {
      dev.log("Failed to initialize Firebase: $e", name: "FirebaseInitializer", error: e);
    }
  }
}
