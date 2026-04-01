import 'package:flutter/foundation.dart';

class PlatformService {
  static bool get isWeb => kIsWeb;
  static bool get isMobile => !kIsWeb;
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  // just_audio_background does not work on web
  // We use a different audio strategy for web
  static bool get supportsBackgroundAudio => !kIsWeb;

  // Hive works on web via IndexedDB
  static bool get supportsLocalStorage => true;

  // Push notifications not supported in PWA on all browsers
  static bool get supportsPushNotifications => !kIsWeb;

  // RevenueCat not needed — using Whop
  static bool get supportsInAppPurchase => false;
}