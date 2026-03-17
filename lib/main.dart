import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/local/story_local_repository.dart';
import 'data/local/progress_repository.dart';              // ← new
import 'models/story_model.dart';
import 'services/push_notification_service.dart';
import 'screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Orientation lock ─────────────────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── System chrome ────────────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:                    Colors.transparent,
    statusBarIconBrightness:           Brightness.light,
    systemNavigationBarColor:          Color(0xFF000000),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // ── Background audio — must init BEFORE Firebase ──────────────────────────
  await JustAudioBackground.init(
    androidNotificationChannelId:   'com.nightmare.daily.audio',
    androidNotificationChannelName: 'Nightmare Daily Audio',
    androidNotificationOngoing:     true,
    androidStopForegroundOnPause:   true,
    androidNotificationIcon:        'drawable/launch_background',
    preloadArtwork:                 false,
  );

  // ── Firebase ──────────────────────────────────────────────────────────────
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Background message handler ────────────────────────────────────────────
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // ── Push notifications ────────────────────────────────────────────────────
  await PushNotificationService.instance.initialize();

  // ── Hive ──────────────────────────────────────────────────────────────────
  await Hive.initFlutter();
  Hive.registerAdapter(StoryModelAdapter());
  await StoryLocalRepository.openBox();
  await ProgressRepository.openBox();                      // ← new

  runApp(
    const ProviderScope(
      child: NightmareDaily(),
    ),
  );
}

class NightmareDaily extends StatelessWidget {
  const NightmareDaily({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nightmare Daily',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.dark,
      theme:     AppTheme.dark,
      home:      const HomeScreen(),
    );
  }
}