import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // A mensagem com notification payload é exibida pelo sistema em background.
  // O processamento de navegação acontece quando o usuário toca nela.
  debugPrint('FCM recebido em background: ${message.messageId}');
}

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<User?>? _authSubscription;
  void Function(String route, Map<String, dynamic> data)? onNotificationTap;

  Future<void> initialize({
    void Function(String route, Map<String, dynamic> data)? onTap,
  }) async {
    onNotificationTap = onTap;
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.isNotEmpty) onNotificationTap?.call(route, {});
      },
    );

    const channel = AndroidNotificationChannel(
      'usage_alerts',
      'Alertas de uso',
      description: 'Alertas dos limites financeiros',
      importance: Importance.high,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    await _saveToken(await _messaging.getToken());
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) async {
      await _saveToken(await _messaging.getToken());
    });
    _tokenSubscription = _messaging.onTokenRefresh.listen(_saveToken);
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(_showForegroundMessage);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) _handleTap(initialMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);
  }

  Future<void> _saveToken(String? token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (token == null || token.isEmpty || user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _showForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'usage_alerts',
          'Alertas de uso',
          channelDescription: 'Alertas dos limites financeiros',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: message.data['route'] as String? ?? '/dashboard',
    );
  }

  void _handleTap(RemoteMessage message) {
    final route = message.data['route'] as String?;
    if (route != null && route.isNotEmpty) {
      onNotificationTap?.call(route, Map<String, dynamic>.from(message.data));
    }
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _foregroundSubscription?.cancel();
    await _authSubscription?.cancel();
  }
}
