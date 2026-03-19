import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:google_fonts/google_fonts.dart';           // ← new
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/local/story_local_repository.dart';
import 'data/local/progress_repository.dart';
import 'data/local/onboarding_repository.dart';
import 'models/story_model.dart';
import 'services/push_notification_service.dart';
import 'services/revenue_cat_service.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:                    Colors.transparent,
    statusBarIconBrightness:           Brightness.light,
    systemNavigationBarColor:          Color(0xFF000000),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  await JustAudioBackground.init(
    androidNotificationChannelId:   'com.nightmare.daily.audio',
    androidNotificationChannelName: 'Nightmare Daily Audio',
    androidNotificationOngoing:     true,
    androidStopForegroundOnPause:   true,
    androidNotificationIcon:        'drawable/launch_background',
    preloadArtwork:                 false,
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await PushNotificationService.instance.initialize();

  await RevenueCatService.instance.initialize();

  await Hive.initFlutter();
  Hive.registerAdapter(StoryModelAdapter());
  await StoryLocalRepository.openBox();
  await ProgressRepository.openBox();
  await OnboardingRepository.openBox();

  // ── Pre-cache fonts before first frame ────────────────────────────────────
  // All five fonts are loaded into memory here so the very first frame
  // renders with the correct typography — no fallback flash ever.
  await GoogleFonts.pendingFonts([
    GoogleFonts.cinzel(),
    GoogleFonts.lora(),
    GoogleFonts.merriweather(),
    GoogleFonts.cormorantGaramond(),
    GoogleFonts.inter(),
  ]);

  // ── Decide the initial route ──────────────────────────────────────────────
  final onboardingRepo    = OnboardingRepository();
  final hasSeenOnboarding = onboardingRepo.hasSeenOnboarding;

  runApp(
    ProviderScope(
      child: NightmareDaily(showOnboarding: !hasSeenOnboarding),
    ),
  );
}

class NightmareDaily extends StatelessWidget {
  final bool showOnboarding;
  const NightmareDaily({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:                     'Nightmare Daily',
      debugShowCheckedModeBanner: false,
      themeMode:                 ThemeMode.dark,
      darkTheme:                 AppTheme.dark,
      theme:                     AppTheme.dark,
      home: showOnboarding
          ? const OnboardingScreen()
          : const HomeScreen(),
    );
  }
}