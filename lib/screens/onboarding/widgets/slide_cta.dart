import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/local/onboarding_repository.dart';
import '../../../services/whop_service.dart';

class SlideCta extends ConsumerStatefulWidget {
  final Future<void> Function() onComplete;
  const SlideCta({super.key, required this.onComplete});

  @override
  ConsumerState<SlideCta> createState() => _SlideCtaState();
}

class _SlideCtaState extends ConsumerState<SlideCta> {
  bool _isLoading = false;

  Future<void> _startFree() async {
    setState(() => _isLoading = true);
    await widget.onComplete();
  }

  Future<void> _goPremium() async {
    // Open Whop checkout in browser
    final uri = Uri.parse(WhopService.checkoutUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    // After returning from browser, complete onboarding
    // User will enter their key when they tap a vault story
    if (mounted) await widget.onComplete();
  }

  Future<void> _enterKey() async {
    // Mark onboarding done first so we go to home screen
    await OnboardingRepository().markOnboardingSeen();
    if (!mounted) return;

    // Navigate to home then show license screen
    await widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color:   AppColors.void_black,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment:  MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            'Your first\nnightmare\nawaits.',
            style: GoogleFonts.cinzel(
              fontSize:   44,
              fontWeight: FontWeight.w700,
              height:     1.1,
              color:      Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            '3 days free. Then \$6.99/month.\n'
            'Cancel anytime on Whop.\n'
            'The dark will always be here.',
            style: GoogleFonts.lora(
              fontSize:  14,
              height:    1.65,
              color:     AppColors.mutedText,
              fontStyle: FontStyle.italic,
            ),
          ),

          const SizedBox(height: 48),

          if (_isLoading)
            const Center(
              child: SizedBox(
                width: 28, height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color:       AppColors.bloodRed,
                ),
              ),
            )
          else ...[

            // ── Primary: Subscribe on Whop ─────────────────────────────
            _CtaButton(
              label:  'UNLOCK THE VAULT — \$6.99/MO',
              filled: true,
              onTap:  _goPremium,
            ),

            const SizedBox(height: 14),

            // ── Secondary: Start free ──────────────────────────────────
            _CtaButton(
              label:  'START FREE',
              filled: false,
              onTap:  _startFree,
            ),

            const SizedBox(height: 20),

            // ── Already have a key ─────────────────────────────────────
            Center(
              child: GestureDetector(
                onTap: _enterKey,
                child: Text(
                  'I ALREADY HAVE A KEY',
                  style: GoogleFonts.inter(
                    fontSize:      9,
                    letterSpacing: 2.5,
                    color:         AppColors.dimText,
                    decoration:    TextDecoration.underline,
                    decorationColor: AppColors.dimText,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CtaButton extends StatefulWidget {
  final String       label;
  final bool         filled;
  final VoidCallback onTap;

  const _CtaButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  @override
  State<_CtaButton> createState() => _CtaButtonState();
}

class _CtaButtonState extends State<_CtaButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: ()  => setState(() => _pressed = false),
      child: AnimatedScale(
        scale:    _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width:    double.infinity,
          padding:  const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: widget.filled
                ? (_pressed
                    ? AppColors.bloodRed.withOpacity(0.85)
                    : AppColors.bloodRed)
                : Colors.transparent,
            border: Border.all(
              color: widget.filled
                  ? AppColors.bloodRed
                  : AppColors.cardBorder,
              width: 0.5,
            ),
            borderRadius: BorderRadius.circular(
                AppConstants.cardBorderRadius),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: GoogleFonts.inter(
                fontSize:      11,
                fontWeight:    FontWeight.w600,
                letterSpacing: 2.5,
                color: widget.filled
                    ? Colors.white
                    : AppColors.mutedText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}