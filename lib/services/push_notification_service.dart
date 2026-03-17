import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'notification_banner_service.dart';
import 'token_upload_service.dart';

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance =
      PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ── Entry point ────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await _requestPermission();
    await NotificationBannerService.instance.initialize();
    await _fetchAndUploadToken();
    _listenTokenRefresh();
    _listenForegroundMessages();
  }

  // ── 1. Permission ──────────────────────────────────────────────────────────

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert:         true,
      announcement:  false,
      badge:         true,
      carPlay:       false,
      criticalAlert: false,
      provisional:   false,
      sound:         true,
    );

    if (kDebugMode) {
      print('[FCM] Permission: ${settings.authorizationStatus.name}');
    }
  }

  // ── 2. Token fetch + upload ────────────────────────────────────────────────

  Future<void> _fetchAndUploadToken() async {
    try {
      if (Platform.isIOS) {
        final apns = await _messaging.getAPNSToken();
        if (kDebugMode) print('[FCM] APNs token: $apns');
      }

      final token = await _messaging.getToken();
      if (token == null) return;

      if (kDebugMode) {
        print('─────────────────────────────────────────');
        print('[FCM] Token: $token');
        print('─────────────────────────────────────────');
      }

      await TokenUploadService.instance.upload(token);

    } catch (e) {
      if (kDebugMode) print('[FCM] Token error: $e');
    }
  }

  // ── 3. Token refresh ───────────────────────────────────────────────────────

  void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      if (kDebugMode) print('[FCM] Token refreshed: $newToken');
      await TokenUploadService.instance.upload(newToken);
    });
  }

  // ── 4. Foreground messages → banner ───────────────────────────────────────

  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('[FCM] Foreground: '
            '${message.notification?.title} — ${message.notification?.body}');
        print('[FCM] Data: ${message.data}');
      }

      final notification = message.notification;
      if (notification != null) {
        NotificationBannerService.instance.show(
          title: notification.title ?? 'Nightmare Daily',
          body:  notification.body  ?? 'A new story awaits.',
          data:  message.data,
        );
      }
    });
  }
}

/// Top-level background handler — must be outside any class.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print('[FCM] Background message: ${message.messageId}');
  }
}