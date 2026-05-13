import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:reco_system/main.dart';
import 'package:reco_system/screens/chat/chat_message.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.instance.setupFlutterNotifications();
  await NotificationService.instance.showNotification(message);
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _messaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();
  bool _isFlutterLocalNotificationsInitialized = false;

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await _requestPermission();
    await _setupMessageHandlers();
    await setupFlutterNotifications();
    final token = await _messaging.getToken();
    print('FCM Token: $token');

    subscribeToTopic('all_devices');
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      announcement: false,
      carPlay: false,
      criticalAlert: false,
    );
    print('Permission status: ${settings.authorizationStatus}');
  }

  Future<void> setupFlutterNotifications() async {
    if (_isFlutterLocalNotificationsInitialized) {
      return;
    }

    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for importance notifications.',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        final payload = details.payload;
        if (payload != null) {
          Map<String, dynamic> payloadData = json.decode(payload);
          _handleBackgroundMessage(payloadData);
        }
      },
    );
    _isFlutterLocalNotificationsInitialized = true;
  }

  Future<void> showNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      final payload = json.encode({
        'type': message.data['type'],
        'senderId': message.data['senderId'],
        'senderUsername': message.data['senderUsername'],
        'chatRoomId': message.data['chatRoomId']
      });

      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription:
                'This channel is used for importance notifications.',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: payload,
      );
    }
  }

  Future<void> _setupMessageHandlers() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((message) async {
      await showNotification(message);
    });

    // Handle when app is in background and user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (message.data['type'] != null) {
        _handleBackgroundMessage(message.data);
      }
    });

    // Handle when app is terminated and user taps notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null && initialMessage.data['type'] != null) {
      _handleBackgroundMessage(initialMessage.data);
    }
  }

  void _handleBackgroundMessage(Map<String, dynamic> data) async {
    print('Handling message: $data');
    if (data['type'] == 'chat') {
      final String? senderId = data['senderId'];
      final String? senderUsername = data['senderUsername'];
      final String? chatRoomId = data['chatRoomId'];

      if (senderId != null && senderUsername != null) {
        try {
          final currentUser = FirebaseAuth.instance.currentUser;
          if (currentUser != null) {
            // Get sender's profile from Firestore
            final senderDoc = await FirebaseFirestore.instance
                .collection('Users Credentials')
                .doc(senderId)
                .get();

            if (senderDoc.exists) {
              navigatorKey.currentState?.pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => ChatMessage(
                    sellerUsername: senderDoc['username'] ?? senderUsername,
                    sellerId: senderId,
                    chatRoomId: chatRoomId, // Pass the chat room ID
                  ),
                ),
                (route) => route.isFirst, // Keep only the first route in stack
              );
              print(
                  'Navigation successful to chat with ${senderDoc['username']}');
            }
          }
        } catch (e) {
          print('Navigation failed: $e');
        }
      } else {
        print('Missing required chat data: senderId or senderUsername');
      }
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await FirebaseMessaging.instance.subscribeToTopic(topic);
    print("Subscribed to $topic");
  }
}
