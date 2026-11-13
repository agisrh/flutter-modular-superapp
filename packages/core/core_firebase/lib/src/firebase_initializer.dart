import 'dart:developer' as dev;
import 'package:core_api/core_api.dart';
import 'package:core_config/core_config.dart';
import 'package:core_storage/core_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'crashlytics_reporter.dart';
import 'notification_service.dart';
import 'firebase_options_production.dart' as prd_options;
import 'firebase_options_development.dart' as dev_options;
import 'firebase_options_staging.dart' as stg_options;

/// Initializes Firebase with the flavor's options, then sets up Crashlytics and push notifications.
class FirebaseInitializer {
  final NotificationService _notificationService;

  FirebaseInitializer(this._notificationService);

  /// The initializer wired to the app storage, used by the app shell.
  factory FirebaseInitializer.withStorage(AppStorage storage) =>
      FirebaseInitializer(NotificationService(storage));

  /// Initializes Firebase and sets up services (Crashlytics & Push Notifications).
  ///
  /// This method is safe to call multiple times. It handles:
  /// 1. Basic Firebase app initialization with flavor-specific options.
  /// 2. Crashlytics setup if enabled via [AppEnv.features.isCrashlyticsEnabled].
  /// 3. Push notification permission and token retrieval.
  Future<void> init() async {
    if (!AppEnv.features.isFirebaseEnabled) {
      dev.log("Firebase is disabled via configuration",
          name: "FirebaseInitializer");
      return;
    }

    try {
      dev.log(
        "Initializing Firebase for flavor: ${AppEnv.flavor.name}",
        name: "FirebaseInitializer",
      );

      if (Firebase.apps.isEmpty) {
        final FirebaseOptions options;
        switch (AppEnv.flavor) {
          case Flavor.development:
            options = dev_options.DefaultFirebaseOptions.currentPlatform;
          case Flavor.staging:
            options = stg_options.DefaultFirebaseOptions.currentPlatform;
          case Flavor.production:
            options = prd_options.DefaultFirebaseOptions.currentPlatform;
        }
        await Firebase.initializeApp(options: options);
      }

      dev.log("Firebase initialized successfully", name: "FirebaseInitializer");

      // Setup Crashlytics
      _setupCrashlytics();

      // Setup push notifications after Firebase is ready
      await _notificationService.requestPermissions();
      await _notificationService.getToken();
    } catch (e) {
      dev.log("Failed to initialize Firebase: $e",
          name: "FirebaseInitializer", error: e);
    }
  }

  void _setupCrashlytics() {
    final isEnabled = AppEnv.features.isCrashlyticsEnabled;

    if (isEnabled) {
      dev.log("Enabling Firebase Crashlytics", name: "FirebaseInitializer");

      // Default to true in non-debug mode, or let the flag decide
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      CrashReporters.use(const CrashlyticsReporter());

      // Pass all uncaught "fatal" errors from the framework to Crashlytics
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    } else {
      dev.log("Firebase Crashlytics is disabled via configuration",
          name: "FirebaseInitializer");
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    }
  }
}
