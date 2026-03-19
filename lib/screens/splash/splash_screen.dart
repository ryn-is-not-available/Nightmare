import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

/// The Flutter-layer splash screen.
/// Shown after the native splash while Firebase, Hive, and fonts load.
/// Navigates automatically when [onInitComplete] fires.
class SplashScreen extends StatefulWidget {
  final Future<void> Function() onInitComplete;

  const SplashScreen({super.key, required this.onInitComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // ── Logo fade ─────────────────────────────────────────────────────────────
  late final AnimationController _logoCtrl;
  late final Animation<double>   _logoFade;
  late final Animation<double>   _logoScale;

  // ── Letter materialization ────────────────────────────────────────────────
  late final AnimationController _textCtrl;

  // ── Exit fade ─────────────────────────────────────────────────────────────
  late final AnimationController _exitCtrl;
  late final Animation<double>   _exitFade;

  // Text to materialize
  static const _line1 = 'NIGHTMARE';
  static const _line2 = 'DAILY';

  // Delay between each letter appearing
  static const _letterDelay = Duration(milliseconds: 80);

  // How many letters are visible
  int _visibleLine1 = 0;
  int _visibleLine2 = 0;

  bool _initDone = false;

  @override
  void initState() {
    super.initState();

    // ── Logo animation ────────────────────────────────────────────────────
    _logoCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1000),
    );
    _logoFade = CurvedAnimation(parent: _logoCtrl, curve: Curves.easeIn);
    _logoScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut),
    );

    // ── Text materialization controller ───────────────────────────────────
    _textCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 100),
    );

    // ── Exit fade ─────────────────────────────────────────────────────────
    _exitCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 600),
    );
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    // 1. Start init in background immediately
    final initFuture = widget.onInitComplete();

    // 2. Fade in logo
    await _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 300));

    // 3. Materialize NIGHTMARE letter by letter
    for (int i = 1; i <= _line1.length; i++) {
      if (!mounted) return;
      setState(() => _visibleLine1 = i);
      await Future.delayed(_letterDelay);
    }

    // Small pause between lines
    await Future.delayed(const Duration(milliseconds: 150));

    // 4. Materialize DAILY letter by letter
    for (int i = 1; i <= _line2.length; i++) {
      if (!mounted) return;
      setState(() => _visibleLine2 = i);
      await Future.delayed(_letterDelay);
    }

    // 5. Wait for init to finish if it hasn't yet
    await initFuture;
    _initDone = true;

    // 6. Hold for a moment so it doesn't feel rushed
    await Future.delayed(const Duration(milliseconds: 600));

    // 7. Fade out everything
    if (!mounted) return;
    await _exitCtrl.forward();
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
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

              // ── Logo ─────────────────────────────────────────────────────
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: Image.asset(
                    'assets/icon.png',
                    width:  90,
                    height: 90,
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // ── NIGHTMARE ─────────────────────────────────────────────────
              _MaterializingText(
                fullText:    _line1,
                visibleCount: _visibleLine1,
                fontSize:    32,
                letterSpacing: 10,
              ),

              const SizedBox(height: 6),

              // ── DAILY ─────────────────────────────────────────────────────
              Row(
                mainAxisSize:       MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Blood red line to the left of DAILY
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width:    _visibleLine2 > 0 ? 24 : 0,
                    height:   1,
                    color:    AppColors.bloodRed,
                    margin:   const EdgeInsets.only(right: 10),
                  ),

                  _MaterializingText(
                    fullText:     _line2,
                    visibleCount: _visibleLine2,
                    fontSize:     18,
                    letterSpacing: 8,
                    color:        AppColors.bloodRed,
                  ),

                  // Blood red line to the right of DAILY
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width:    _visibleLine2 > 0 ? 24 : 0,
                    height:   1,
                    color:    AppColors.bloodRed,
                    margin:   const EdgeInsets.only(left: 10),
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

// ── Materializing text widget ─────────────────────────────────────────────────

class _MaterializingText extends StatelessWidget {
  final String  fullText;
  final int     visibleCount;
  final double  fontSize;
  final double  letterSpacing;
  final Color   color;

  const _MaterializingText({
    required this.fullText,
    required this.visibleCount,
    required this.fontSize,
    required this.letterSpacing,
    this.color = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(fullText.length, (i) {
        final visible = i < visibleCount;
        return AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity:  visible ? 1.0 : 0.0,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 200),
            offset:   visible ? Offset.zero : const Offset(0, 0.3),
            curve:    Curves.easeOut,
            child: Text(
              fullText[i],
              style: GoogleFonts.cinzel(
                fontSize:      fontSize,
                fontWeight:    FontWeight.w700,
                letterSpacing: letterSpacing,
                color:         color,
              ),
            ),
          ),
        );
      }),
    );
  }
}