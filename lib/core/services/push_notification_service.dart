import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';

class PushNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Stream controller to broadcast messages to the app
  static final StreamController<RemoteMessage> _messageStreamController =
      StreamController<RemoteMessage>.broadcast();

  static Stream<RemoteMessage> get onMessage => _messageStreamController.stream;

  static Future<void> initialize() async {
    // 1. Request Permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print(
          "🔔 Foreground Message: ${message.data['type']} - ${message.notification?.title}");
      _messageStreamController.add(message);
    });

    // 3. Handle clicks (when app is in background but not terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("🔔 Clicked Message: ${message.data['type']}");
      _messageStreamController.add(message);
    });

    // Handle initial message (when app is opened from terminated state via notification)
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      print("🔔 Initial Message: ${initialMessage.data['type']}");
      _messageStreamController.add(initialMessage);
    }
  }

  static Future<String?> getToken() => _messaging.getToken();
}
