import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationBannerService {
  NotificationBannerService._();
  static final NotificationBannerService instance =
      NotificationBannerService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _channelId   = 'nightmare_daily_channel';
  static const _channelName = 'Daily Stories';
  static const _channelDesc = 'New horror story notifications';

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS:     iosInit,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onTap,
    );

    // ── THE FIX: Do not run Android platform code if we are on Web ─────────
    if (!kIsWeb && Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance:  Importance.high,
          playSound:   true,
          showBadge:   true,
        ),
      );
    }

    if (kDebugMode) print('[Banner] NotificationBannerService ready');
  }

  // ── Show ───────────────────────────────────────────────────────────────────

  Future<void> show({
    required String           title,
    required String           body,
    Map<String, dynamic>?     data,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance:         Importance.high,
      priority:           Priority.high,
      playSound:          true,
      enableVibration:    true,
      color:              const Color(0xFF8B0000),
      largeIcon:          const DrawableResourceAndroidBitmap(
                              '@mipmap/ic_launcher'),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS:     iosDetails,
    );

    // Note: flutter_local_notifications has limited support on web.
    // If you want custom foreground web popups later, we can build a custom Flutter SnackBar here instead.
    await _plugin.show(
      id:                  0,
      title:               title,
      body:                body,
      notificationDetails: details,
      payload:             data?.toString(),
    );

    if (kDebugMode) print('[Banner] Showed notification: $title');
  }

  // ── Tap handler ────────────────────────────────────────────────────────────

  void _onTap(NotificationResponse response) {
    if (kDebugMode) {
      print('[Banner] Tapped. Payload: ${response.payload}');
    }
    // TODO(step8): navigate to HomeScreen and trigger a refresh
  }
}