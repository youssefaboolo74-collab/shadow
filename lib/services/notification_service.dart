import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint(
    'FCM BACKGROUND RECEIVED: ${message.messageId}',
  );
}

class NotificationService {
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static Future<void> initialize() async {
    final messaging = FirebaseMessaging.instance;

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'Notification permission: ${settings.authorizationStatus}',
    );

    final token = await messaging.getToken();

    if (kDebugMode && token != null) {
      debugPrint('FCM Token: $token');
    }

    FirebaseMessaging.onMessage.listen((message) {
  debugPrint(
    'FCM FOREGROUND RECEIVED: ${message.messageId}',
  );

  final title = message.notification?.title ?? 'Shadow';
  final body = message.notification?.body ??
      'You have a new notification.';

  messengerKey.currentState?.showSnackBar(
    SnackBar(
      content: Text('$title: $body'),
      duration: const Duration(seconds: 4),
    ),
  );
});
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notification opened: ${message.messageId}');
    });

    final initialMessage = await messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint(
        'App opened from notification: ${initialMessage.messageId}',
      );
    }
  }
}
