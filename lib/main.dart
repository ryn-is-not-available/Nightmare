import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';   // ← new
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/local/story_local_repository.dart';
import 'models/story_model.dart';
import 'services/push_notification_service.dart';               // ← new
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

  // ── Firebase ─────────────────────────────────────────────────────────────
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Background message handler ────────────────────────────────────────────
  // Must be registered immediately after Firebase.initializeApp() and before
  // any other Firebase calls. FCM requires a top-level function here.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // ── Push notifications ────────────────────────────────────────────────────
  // Requests permission, fetches token, wires foreground listener.
  await PushNotificationService.instance.initialize();

  // ── Hive ─────────────────────────────────────────────────────────────────
  await Hive.initFlutter();
  Hive.registerAdapter(StoryModelAdapter());
  await StoryLocalRepository.openBox();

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