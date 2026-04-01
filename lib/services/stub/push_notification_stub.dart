// Stub for web — push notifications handled differently
class PushNotificationService {
  static final PushNotificationService instance =
      PushNotificationService._();
  PushNotificationService._();

  Future<void> initialize() async {
    // No-op on web
  }
}

Future<void> firebaseMessagingBackgroundHandler(dynamic message) async {
  // No-op on web
}