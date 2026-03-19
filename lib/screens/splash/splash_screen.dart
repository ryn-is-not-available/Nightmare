import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final Future<void> Function() onInitComplete;
  const SplashScreen({super.key, required this.onInitComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // ── One controller per text line ──────────────────────────────────────────
  late final AnimationController _line1Ctrl;
  late final AnimationController _line2Ctrl;
  late final AnimationController _lineAccentCtrl;
  late final AnimationController _exitCtrl;

  late final Animation<double> _line1Fade;
  late final Animation<double> _line1Slide;
  late final Animation<double> _line2Fade;
  late final Animation<double> _line2Slide;
  late final Animation<double> _accentWidth;
  late final Animation<double> _exitFade;

  // ── Cache text styles so they are never rebuilt ───────────────────────────
  late final TextStyle _nightmareStyle;
  late final TextStyle _dailyStyle;

  static const _line1 = 'NIGHTMARE';
  static const _line2 = 'DAILY';

  // How many letters visible — drives the ClipRect width trick
  int _visibleLine1 = 0;
  int _visibleLine2 = 0;

  static const _letterDelay = Duration(milliseconds: 75);

  @override
  void initState() {
    super.initState();

    // Cache styles once — never rebuilt
    _nightmareStyle = GoogleFonts.cinzel(
      fontSize:      32,
      fontWeight:    FontWeight.w700,
      letterSpacing: 10,
      color:         AppColors.offWhite,
    );
    _dailyStyle = GoogleFonts.cinzel(
      fontSize:      18,
      fontWeight:    FontWeight.w700,
      letterSpacing: 8,
      color:         AppColors.bloodRed,
    );

    // ── Line 1 controller ─────────────────────────────────────────────────
    _line1Ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 200),
    );
    _line1Fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _line1Ctrl, curve: Curves.easeIn),
    );
    _line1Slide = Tween<double>(begin: 8.0, end: 0.0).animate(
      CurvedAnimation(parent: _line1Ctrl, curve: Curves.easeOut),
    );

    // ── Line 2 controller ─────────────────────────────────────────────────
    _line2Ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 200),
    );
    _line2Fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _line2Ctrl, curve: Curves.easeIn),
    );
    _line2Slide = Tween<double>(begin: 8.0, end: 0.0).animate(
      CurvedAnimation(parent: _line2Ctrl, curve: Curves.easeOut),
    );

    // ── Accent lines controller ───────────────────────────────────────────
    _lineAccentCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 400),
    );
    _accentWidth = Tween<double>(begin: 0.0, end: 24.0).animate(
      CurvedAnimation(parent: _lineAccentCtrl, curve: Curves.easeOut),
    );

    // ── Exit controller ───────────────────────────────────────────────────
    _exitCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 700),
    );
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn),
    );

    _startSequence();
  }

Future<void> _startSequence() async {
    // Fire init immediately in background
    final initFuture = widget.onInitComplete();

    // Longer initial pause — gives the main thread time to breathe
    // after the heavy init work (Firebase, Hive, RevenueCat) settles.
    // This is what eliminates the frame skip on the first letters.
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // ── Materialize NIGHTMARE ─────────────────────────────────────────────
    for (int i = 1; i <= _line1.length; i++) {
      if (!mounted) return;
      setState(() => _visibleLine1 = i);
      _line1Ctrl
        ..reset()
        ..forward();
      await Future.delayed(_letterDelay);
    }

    await Future.delayed(const Duration(milliseconds: 200));

    // ── Materialize DAILY ─────────────────────────────────────────────────
    _lineAccentCtrl.forward();

    for (int i = 1; i <= _line2.length; i++) {
      if (!mounted) return;
      setState(() => _visibleLine2 = i);
      _line2Ctrl
        ..reset()
        ..forward();
      await Future.delayed(_letterDelay);
    }

    // Wait for init to finish if it hasn't yet
    await initFuture;

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    await _exitCtrl.forward();
  }

  @override
  void dispose() {
    _line1Ctrl.dispose();
    _line2Ctrl.dispose();
    _lineAccentCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _exitFade,
      child: Scaffold(
        backgroundColor: AppColors.void_black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // ── NIGHTMARE ─────────────────────────────────────────────────
              _LetterRevealText(
                fullText:     _line1,
                visibleCount: _visibleLine1,
                style:        _nightmareStyle,
                fadeAnim:     _line1Fade,
                slideAnim:    _line1Slide,
              ),

              const SizedBox(height: 10),

              // ── ── DAILY ── ───────────────────────────────────────────────
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Left accent line
                  AnimatedBuilder(
                    animation: _accentWidth,
                    builder: (_, __) => Container(
                      width:  _accentWidth.value,
                      height: 1,
                      color:  AppColors.bloodRed,
                      margin: const EdgeInsets.only(right: 10),
                    ),
                  ),

                  _LetterRevealText(
                    fullText:     _line2,
                    visibleCount: _visibleLine2,
                    style:        _dailyStyle,
                    fadeAnim:     _line2Fade,
                    slideAnim:    _line2Slide,
                  ),

                  // Right accent line
                  AnimatedBuilder(
                    animation: _accentWidth,
                    builder: (_, __) => Container(
                      width:  _accentWidth.value,
                      height: 1,
                      color:  AppColors.bloodRed,
                      margin: const EdgeInsets.only(left: 10),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Letter reveal text ────────────────────────────────────────────────────────
// Renders the full text invisibly to lock in the layout width,
// then reveals letters by switching their color from transparent to visible.
// This avoids layout shifts and widget tree churn on every letter tick.

class _LetterRevealText extends StatelessWidget {
  final String            fullText;
  final int               visibleCount;
  final TextStyle         style;
  final Animation<double> fadeAnim;
  final Animation<double> slideAnim;

  const _LetterRevealText({
    required this.fullText,
    required this.visibleCount,
    required this.style,
    required this.fadeAnim,
    required this.slideAnim,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([fadeAnim, slideAnim]),
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(fullText.length, (i) {
            final isVisible     = i < visibleCount;
            final isJustRevealed = i == visibleCount - 1;

            // All letters always in tree — only color changes
            // This prevents layout jank from widgets entering/leaving
            final color = isVisible
                ? (isJustRevealed
                    // Newly revealed letter gets the fade+slide animation
                    ? (style.color ?? Colors.white)
                        .withOpacity(fadeAnim.value)
                    // Already visible letters — full opacity, static
                    : (style.color ?? Colors.white))
                : Colors.transparent;   // Hidden but still takes space

            return Transform.translate(
              offset: Offset(
                0,
                isJustRevealed ? slideAnim.value : 0,
              ),
              child: Text(
                fullText[i],
                style: style.copyWith(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}
