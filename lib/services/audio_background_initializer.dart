import 'package:just_audio_background/just_audio_background.dart';

class AudioBackgroundInitializer {
  static Future<void> init() async {
    await JustAudioBackground.init(
      androidNotificationChannelId:   'com.nightmare.daily.audio',
      androidNotificationChannelName: 'Nightmare Daily Audio',
      androidNotificationOngoing:     true,
      androidStopForegroundOnPause:   true,
      androidNotificationIcon:        'drawable/launch_background',
      preloadArtwork:                 false,
    );
  }
}