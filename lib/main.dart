import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/local/story_local_repository.dart';
import 'data/local/progress_repository.dart';
import 'data/local/onboarding_repository.dart';
import 'models/story_model.dart';
import 'services/push_notification_service.dart';
import 'services/revenue_cat_service.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';


void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  // Keep native splash visible until we are ready
  FlutterNativeSplash.preserve(widgetsBinding: binding);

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

  // Remove native splash — Flutter splash takes over from here
  FlutterNativeSplash.remove();

  runApp(
    const ProviderScope(
      child: NightmareDaily(),
    ),
  );
}

// ── All heavy init — runs in parallel with splash animation ──────────────────

Future<void> appInit() async {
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

  await GoogleFonts.pendingFonts([
    GoogleFonts.cinzel(),
    GoogleFonts.lora(),
    GoogleFonts.merriweather(),
    GoogleFonts.cormorantGaramond(),
    GoogleFonts.inter(),
  ]);
}

// ── Root app ──────────────────────────────────────────────────────────────────

class NightmareDaily extends StatelessWidget {
  const NightmareDaily({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:                     'Nightmare Daily',
      debugShowCheckedModeBanner: false,
      themeMode:                 ThemeMode.dark,
      darkTheme:                 AppTheme.dark,
      theme:                     AppTheme.dark,
      home:                      const _AppEntry(),
    );
  }
}

// ── Entry point — decides splash vs onboarding vs home ───────────────────────

class _AppEntry extends StatelessWidget {
  const _AppEntry();

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      onInitComplete: () async {
        await appInit();

        // After init, navigate to the correct screen
        final hasSeenOnboarding =
            OnboardingRepository().hasSeenOnboarding;

        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => hasSeenOnboarding
                ? const HomeScreen()
                : const OnboardingScreen(),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      },
    );
  }
}