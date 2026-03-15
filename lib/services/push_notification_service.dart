import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Handles all Firebase Cloud Messaging concerns in one place.
///
/// Responsibilities:
///   1. Request notification permission from the user (iOS + Android 13+)
///   2. Retrieve and print the FCM token for manual test targeting
///   3. Listen for foreground messages and log them
///   4. Refresh the token if FCM rotates it (long-lived installs)
///
/// In a future step this class will also handle tap-on-notification
/// navigation by storing the initial message and routing accordingly.
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ── Entry point ────────────────────────────────────────────────────────────
  // Call once from main() after Firebase.initializeApp().

  Future<void> initialize() async {
    await _requestPermission();
    await _printToken();
    _listenTokenRefresh();
    _listenForegroundMessages();
    await _configureAndroidChannel();
  }

  // ── 1. Permission ──────────────────────────────────────────────────────────

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert:         true,
      announcement:  false,
      badge:         true,
      carPlay:       false,
      criticalAlert: false,
      provisional:   false,   // true = silent delivery on iOS without prompt
      sound:         true,
    );

    if (kDebugMode) {
      print('[FCM] Permission status: ${settings.authorizationStatus.name}');
    }
  }

  // ── 2. Token ───────────────────────────────────────────────────────────────

  Future<void> _printToken() async {
    try {
      // On iOS the APNs token must be registered before FCM can issue a token.
      // getAPNSToken() is a no-op on Android.
      if (Platform.isIOS) {
        final apns = await _messaging.getAPNSToken();
        if (kDebugMode) {
          print('[FCM] APNs token: $apns');
        }
      }

      final token = await _messaging.getToken();
      if (kDebugMode) {
        print('─────────────────────────────────────────────');
        print('[FCM] Device token (use this to test):');
        print(token);
        print('─────────────────────────────────────────────');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[FCM] Failed to get token: $e');
      }
    }
  }

  // ── 3. Token refresh ───────────────────────────────────────────────────────
  // FCM can rotate tokens (e.g. after app restore from backup).
  // In Step 7+ we will upload the new token to Firestore here.

  void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) {
      if (kDebugMode) {
        print('[FCM] Token refreshed: $newToken');
      }
      // TODO(step7): upload newToken to Firestore against the user's document
    });
  }

  // ── 4. Foreground messages ─────────────────────────────────────────────────
  // When the app is open and in the foreground, FCM does NOT automatically
  // show a system notification on either platform — your app must handle it.

  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('[FCM] ── Foreground message received ──────────────');
        print('[FCM] Message ID   : ${message.messageId}');
        print('[FCM] Notification : ${message.notification?.title} '
            '— ${message.notification?.body}');
        print('[FCM] Data payload : ${message.data}');
        print('[FCM] ─────────────────────────────────────────────');
      }

      // TODO(step7): show an in-app banner using an overlay or
      // a package like flutter_local_notifications so the user
      // sees the "new story available" nudge while reading.
    });
  }

  // ── 5. Android notification channel ───────────────────────────────────────
  // Android 8+ requires a channel to be declared. This sets the default
  // channel that matches the one you will configure in the Firebase console.

  Future<void> _configureAndroidChannel() async {
    if (!Platform.isAndroid) return;

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // ── Background / terminated message handler ────────────────────────────────
  // Must be a top-level function (not a class method) — registered below.
  // Called by the OS when a data-only message arrives and the app is killed.
}

/// Top-level background handler — must live outside any class.
/// FCM spawns an isolate to call this, so do NOT touch UI here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase is already initialised by the isolate before this is called,
  // but Hive is not — do not touch local storage here.
  if (kDebugMode) {
    print('[FCM] Background message: ${message.messageId}');
    print('[FCM] Data: ${message.data}');
  }
}