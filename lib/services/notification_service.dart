import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final _messaging = FirebaseMessaging.instance;

  static Future<String?> init() async {
    // Request permission (iOS prompts user, Android 13+ prompts user)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return null;
    }

    // Handle foreground messages (show a local log; you can add a banner here)
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint(
        '🔔 FCM foreground: ${message.notification?.title} — ${message.notification?.body}',
      );
    });

    // Get device token
    try {
      final token = await _messaging.getToken();
      debugPrint('📱 FCM token: $token');
      return token;
    } catch (e) {
      debugPrint('FCM token error: $e');
      return null;
    }
  }

  static Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      debugPrint('FCM getToken error: $e');
      return null;
    }
  }
}
