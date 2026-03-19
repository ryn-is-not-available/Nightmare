import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../providers/entitlement_provider.dart';
import '../../../services/revenue_cat_service.dart';

class SlideCta extends ConsumerStatefulWidget {
  final Future<void> Function() onComplete;
  const SlideCta({super.key, required this.onComplete});

  @override
  ConsumerState<SlideCta> createState() => _SlideCtaState();
}

class _SlideCtaState extends ConsumerState<SlideCta> {
  bool          _isLoading   = false;
  Offerings?    _offerings;
  String?       _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    final offerings = await RevenueCatService.instance.fetchOfferings();
    if (mounted) setState(() => _offerings = offerings);
  }

  Future<void> _startFree() async {
    setState(() => _isLoading = true);
    await widget.onComplete();
  }

  Future<void> _goPremium() async {
    final package = _offerings?.current?.availablePackages
        .firstWhere(
          (p) => p.packageType == PackageType.monthly,
          orElse: () => _offerings!.current!.availablePackages.first,
        );

    if (package == null) {
      setState(() =>
          _errorMessage = 'Products unavailable. Try again later.');
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref
        .read(entitlementProvider.notifier)
        .purchase(package);

    if (success) {
      await widget.onComplete();
    } else {
      setState(() {
        _isLoading    = false;
        _errorMessage = 'Purchase failed. Try again.';
      });
    }
  }

  Future<void> _restore() async {
    setState(() => _isLoading = true);
    final success =
        await ref.read(entitlementProvider.notifier).restore();
    if (success) {
      await widget.onComplete();
    } else {
      setState(() {
        _isLoading    = false;
        _errorMessage = 'Nothing to restore.';
      });
    }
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
            'No commitment. Cancel anytime.\n'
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

            // ── Premium button ──────────────────────────────────────────
            _CtaButton(
              label:       'GO PREMIUM  —  \$6.99 / MO',
              filled:      true,
              onTap:       _goPremium,
            ),

            const SizedBox(height: 14),

            // ── Free button ─────────────────────────────────────────────
            _CtaButton(
              label:       'START FREE',
              filled:      false,
              onTap:       _startFree,
            ),

            const SizedBox(height: 20),

            // ── Restore ─────────────────────────────────────────────────
            Center(
              child: GestureDetector(
                onTap: _restore,
                child: Text(
                  'RESTORE PURCHASES',
                  style: GoogleFonts.inter(
                    fontSize:   9,
                    letterSpacing: 2.5,
                    color:      AppColors.dimText,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.dimText,
                  ),
                ),
              ),
            ),
          ],

          // ── Error message ───────────────────────────────────────────────
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Center(
              child: Text(
                _errorMessage!,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color:    AppColors.bloodRed,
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
            color:        widget.filled
                ? (_pressed ? AppColors.bloodRed.withOpacity(0.85)
                            : AppColors.bloodRed)
                : Colors.transparent,
            border:       Border.all(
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
                fontSize:   11,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.5,
                color:      widget.filled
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