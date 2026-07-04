import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.showLocalNotification(message);
}

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'foodrush_orders', 'Order Updates',
    description: 'Notifications for your FoodRush orders',
    importance: Importance.high,
  );

static Future<void> init() async {
  try {
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _local.initialize(
      const InitializationSettings(
        android: android,
        iOS: ios,
      ),
    );

    final androidImpl =
        _local.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidImpl?.createNotificationChannel(_channel);

    FirebaseMessaging.onMessage.listen((msg) {
      showLocalNotification(msg);
    });

  } catch (e) {
    debugPrint("Notification init error: $e");
  }
}

  static Future<String?> getToken() => _fcm.getToken();

  static Future<void> saveTokenToServer(String userId) async {
    final token = await getToken();
    if (token != null) {
      // Save to Firestore
      // await FirebaseService.updateUser(userId, {'fcmToken': token});
    }
  }

  static Future<void> showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id, _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFFE8A020),
        ),
        iOS: const DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true),
      ),
      payload: message.data['orderId'],
    );
  }

  static void _onTapNotification(NotificationResponse response) {
    // Navigate to order tracking
    // NavigationService.navigateTo('/track-order', arguments: response.payload);
  }

  static Future<void> subscribeToOrderTopic(String orderId) =>
      _fcm.subscribeToTopic('order_$orderId');

  static Future<void> unsubscribeFromOrderTopic(String orderId) =>
      _fcm.unsubscribeFromTopic('order_$orderId');

  static Future<void> clearBadge() async =>
      await _local.cancelAll();
}
