// Stub for web — just_audio_background not supported on web
class JustAudioBackground {
  static Future<void> init({
    required String androidNotificationChannelId,
    required String androidNotificationChannelName,
    bool androidNotificationOngoing = false,
    bool androidStopForegroundOnPause = true,
    String? androidNotificationIcon,
    bool preloadArtwork = false,
  }) async {
    // No-op on web
  }
}