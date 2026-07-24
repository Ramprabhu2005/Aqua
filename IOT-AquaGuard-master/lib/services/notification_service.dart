import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize FCM and save token to Firestore
  static Future<void> initialize(BuildContext context) async {
    // Request permissions (iOS)
    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    // Get FCM token
    final token = await _fcm.getToken();
    if (token != null) {
      print("📱 FCM Token: $token");
      await _firestore.collection("UsersTokens").doc(token).set({
        "createdAt": FieldValue.serverTimestamp(),
      });
    }

    // Foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      print("⚡ Foreground notification: ${message.notification?.title}");
      // Optionally, show a dialog/snackbar here
    });

    // When notification is tapped
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("📩 Notification clicked: ${message.notification?.body}");
      // Example: navigate to HomeScreen or specific screen
      if (message.data['screen'] == 'history' && context.mounted) {
        Navigator.pushNamed(context, '/home');
      }
    });
  }

  /// Background message handler
  static Future<void> backgroundHandler(RemoteMessage message) async {
    print("📩 Background notification received: ${message.notification?.title}");
  }
}
