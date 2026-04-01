import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/local/story_local_repository.dart';
import 'data/local/progress_repository.dart';
import 'data/local/onboarding_repository.dart';
import 'data/local/streak_repository.dart';
import 'models/story_model.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'data/local/license_repository.dart';

// ── Conditional imports for mobile-only packages ──────────────────────────────
// On web these resolve to stub files that are no-ops.
// On mobile they resolve to the real implementations.

import 'services/audio_background_initializer.dart';
import 'services/push_notification_service.dart'
    if (dart.library.html) 'services/stub/push_notification_stub.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Mobile only setup ─────────────────────────────────────────────────────
  if (!kIsWeb) {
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

    // Initialize background audio on mobile only
    await AudioBackgroundInitializer.init();
  }

  // ── Firebase — works on all platforms ────────────────────────────────────
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Mobile only services ──────────────────────────────────────────────────
  if (!kIsWeb) {
    await PushNotificationService.instance.initialize();
  }

  // ── Hive — works on web via IndexedDB ─────────────────────────────────────
  await Hive.initFlutter();
  Hive.registerAdapter(StoryModelAdapter());
  await StoryLocalRepository.openBox();
  await ProgressRepository.openBox();
  await OnboardingRepository.openBox();
  await StreakRepository.openBox();
  await LicenseRepository.openBox();


  // ── Pre-cache fonts ───────────────────────────────────────────────────────
  await GoogleFonts.pendingFonts([
    GoogleFonts.cinzel(),
    GoogleFonts.lora(),
    GoogleFonts.merriweather(),
    GoogleFonts.cormorantGaramond(),
    GoogleFonts.inter(),
  ]);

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
      title:                     'Nightmare Daily',
      debugShowCheckedModeBanner: false,
      themeMode:                 ThemeMode.dark,
      darkTheme:                 AppTheme.dark,
      theme:                     AppTheme.dark,
      home:                      const _AppEntry(),
    );
  }
}

class _AppEntry extends StatelessWidget {
  const _AppEntry();

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      onInitComplete: () async {
        // Record app open for streak tracking
        await StreakRepository().recordOpen();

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