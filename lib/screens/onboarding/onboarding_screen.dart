import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/onboarding_repository.dart';
import '../../providers/entitlement_provider.dart';
import '../../screens/home/home_screen.dart';
import 'widgets/slide_hook.dart';
import 'widgets/slide_what_we_are.dart';
import 'widgets/slide_pricing.dart';
import 'widgets/slide_cta.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final int _totalPages = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve:    Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    await OnboardingRepository().markOnboardingSeen();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child:   child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.void_black,
      body: Stack(
        children: [

          // ── Page content ─────────────────────────────────────────────────
          PageView(
            controller:  _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: [
              SlideHook(onNext: _nextPage),
              SlideWhatWeAre(onNext: _nextPage),
              SlidePricing(onNext: _nextPage),
              SlideCta(onComplete: _completeOnboarding),
            ],
          ),

          // ── Progress dots ─────────────────────────────────────────────────
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 32,
            left:   0,
            right:  0,
            child:  _ProgressDots(
              total:   _totalPages,
              current: _currentPage,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Progress dots ─────────────────────────────────────────────────────────────

class _ProgressDots extends StatelessWidget {
  final int total;
  final int current;

  const _ProgressDots({required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin:   const EdgeInsets.symmetric(horizontal: 4),
          width:    active ? 24 : 6,
          height:   6,
          decoration: BoxDecoration(
            color:        active ? AppColors.bloodRed : AppColors.ashGrey,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}