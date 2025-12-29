// lib/services/firebase_messaging_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'local_notifications_service.dart';

class FirebaseMessagingService {
  FirebaseMessagingService._internal();

  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();

  factory FirebaseMessagingService.instance() => _instance;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  bool _initialized = false;

  /// Background handler (app yopiq / background bo'lganda kelgan push)
  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('🔔 [BG] message: ${message.messageId}');
  }

  Future<void> init() async {
    if (_initialized) return;

    // Permission so'rash
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔔 FCM permission: ${settings.authorizationStatus}');

    // Token olish
    final token = await _messaging.getToken();
    print('🔑 FCM Token: $token');

    // Agar kerak bo'lsa topic
    // await _messaging.subscribeToTopic('all_users');

    // Background handler ulash
    FirebaseMessaging.onBackgroundMessage(
        FirebaseMessagingService.firebaseMessagingBackgroundHandler);

    // Foreground notificationlar
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📩 [FG] message: ${message.messageId}');
      final notification = message.notification;

      if (notification != null) {
        LocalNotificationsService.instance().showNotification(
          notification.title,
          notification.body,
          message.data.toString(),
        );
      }
    });

    // Notification bosilib app ochilganda (background → foreground)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📩 onMessageOpenedApp: ${message.messageId}');
    });

    // App terminate holatda notification bosilib ochilgan bo'lsa
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      print('📩 initialMessage (terminated): ${initialMessage.messageId}');
    }

    _initialized = true;
  }
}
