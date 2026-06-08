// ============================================================
// ARCHIVO: lib/services/notification_service.dart
// DESCRIPCIÓN: Notificaciones push con FCM (sin local notifications)
// ============================================================

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Mensaje en background: ${message.messageId}');
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Mensaje recibido: ${message.notification?.title}');
      });

      await saveTokenToFirestore();

      _messaging.onTokenRefresh.listen((token) async {
        await _saveToken(token);
      });
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  static Future<void> saveTokenToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final token = await _messaging.getToken();
    if (token == null) return;
    await _saveToken(token);
  }

  static Future<void> _saveToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'fcmToken': token});
      debugPrint('Token FCM guardado');
    } catch (e) {
      debugPrint('Error guardando FCM token (no crítico): $e');
    }
  }

  // ═══════════════════════════════════════════════
  // LEGACY — No usar.
  // notifyParent() fue eliminada porque:
  // 1. Usaba linkedParentId que ya no existe.
  // 2. Escribía en 'notifications' (create: false).
  // 3. No usaba FCM correctamente.
  // ═══════════════════════════════════════════════
}