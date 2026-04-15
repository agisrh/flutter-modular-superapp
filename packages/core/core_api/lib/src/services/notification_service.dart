import 'dart:developer' as dev;
import 'package:meta/meta.dart';
import 'package:injectable/injectable.dart';
import 'package:core_storage/core_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

@lazySingleton
class NotificationService {
  FirebaseMessaging? _fcmOverride;
  final AppStorage _storage;

  NotificationService(this._storage);

  /// Allows injecting a mock [FirebaseMessaging] instance for testing.
  @visibleForTesting
  void setFcmForTesting(FirebaseMessaging fcm) => _fcmOverride = fcm;

  FirebaseMessaging get _fcm => _fcmOverride ?? FirebaseMessaging.instance;

  /// Get FCM Token for this device.
  /// Can be used to send notifications to specific devices.
  Future<String?> getToken() async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        _storage.fcmToken = token;
        dev.log("FCM Token saved to storage: ${_storage.fcmToken}",
            name: "NotificationService");
      }
      return token;
    } catch (e) {
      dev.log("Error getting FCM Token: $e",
          name: "NotificationService", error: e);
      return null;
    }
  }

  /// Request notification permissions (Required for iOS and Android 13+).
  Future<void> requestPermissions() async {
    try {
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        dev.log("Notification Permission Granted", name: "NotificationService");
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        dev.log("Notification Permission Provisionally Granted",
            name: "NotificationService");
      } else {
        dev.log("Notification Permission Denied", name: "NotificationService");
      }
    } catch (e) {
      dev.log("Error requesting notification permissions: $e",
          name: "NotificationService", error: e);
    }
  }

  /// Subscribe to a specific topic dynamically.
  Future<void> subscribe(String topic) async {
    try {
      await _fcm.subscribeToTopic(topic);
      dev.log("Subscribed to topic: $topic", name: "NotificationService");
    } catch (e) {
      dev.log("Error subscribing to topic $topic: $e",
          name: "NotificationService", error: e);
    }
  }

  /// Unsubscribe from a specific topic.
  Future<void> unsubscribe(String topic) async {
    try {
      await _fcm.unsubscribeFromTopic(topic);
      dev.log("Unsubscribed from topic: $topic", name: "NotificationService");
    } catch (e) {
      dev.log("Error unsubscribing from topic $topic: $e",
          name: "NotificationService", error: e);
    }
  }

  /// Listener for token refresh by Firebase.
  void listenToTokenRefresh(Function(String token) onRefresh) {
    _fcm.onTokenRefresh.listen(onRefresh);
  }
}
