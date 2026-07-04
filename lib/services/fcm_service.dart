import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FcmService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// ✅ Initialize FCM
  static Future<void> init() async {
    try {
      // 1️⃣ Request permissions
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        debugPrint('❌ FCM permission denied');
        return;
      }

      debugPrint('✅ FCM permission granted');

      // 2️⃣ Initialize local notifications
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings();

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('👆 Notification tapped: ${response.payload}');
          // Navigate to order tracking
          // NavigationService.navigateTo('/track-order', arguments: response.payload);
        },
      );

      // 3️⃣ Create Android notification channel
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'foodrush_orders',
        'FoodRush Orders',
        description: 'Real-time order updates',
        importance: Importance.high,
      );

      final androidImpl =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidImpl?.createNotificationChannel(channel);

      // 4️⃣ Listen to foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _showLocalNotification(message);
      });

      // 5️⃣ Listen to background/terminated messages
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('📩 App opened from notification: ${message.data}');
        // Navigate to order details
      });

      // 6️⃣ Get and save token
      await _saveTokenToFirestore();

      debugPrint('✅ FCM Service initialized successfully');
    } catch (e) {
      debugPrint('❌ FCM init error: $e');
    }
  }

  /// ✅ Show local notification
  static void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'foodrush_orders',
      'FoodRush Orders',
      channelDescription: 'Real-time order updates',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFE8A020),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      ),
      payload: message.data['orderId'],
    );
  }

  /// ✅ Save FCM token to Firestore
  static Future<void> _saveTokenToFirestore() async {
    try {
      String? token = await _fcm.getToken();
      final user = FirebaseAuth.instance.currentUser;

      if (token != null && user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        debugPrint('✅ FCM token saved for user: ${user.uid}');
        debugPrint('📱 Token: $token');
      }
    } catch (e) {
      debugPrint('❌ Failed to save FCM token: $e');
    }
  }

  /// ✅ Refresh token (call after login/signup)
  static Future<void> refreshToken() async {
    await _saveTokenToFirestore();
  }

  /// ✅ Get device token (for testing)
  static Future<String?> getToken() async {
    return await _fcm.getToken();
  }
}
