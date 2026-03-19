import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/entitlement_provider.dart';
import '../../services/revenue_cat_service.dart';

/// Bottom sheet paywall — shown when a free user taps a locked story.
/// Call via: PaywallScreen.show(context)
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context:           context,
      isScrollControlled: true,
      backgroundColor:   Colors.transparent,
      builder:           (_) => const PaywallScreen(),
    );
  }

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool       _isLoading = false;
  Offerings? _offerings;
  String?    _error;

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    final o = await RevenueCatService.instance.fetchOfferings();
    if (mounted) setState(() => _offerings = o);
  }

  Future<void> _purchase() async {
    final package = _offerings?.current?.availablePackages
        .firstWhere(
          (p) => p.packageType == PackageType.monthly,
          orElse: () => _offerings!.current!.availablePackages.first,
        );

    if (package == null) {
      setState(() => _error = 'Products unavailable. Try again later.');
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref
        .read(entitlementProvider.notifier)
        .purchase(package);

    if (success && mounted) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isLoading = false;
        _error     = 'Purchase failed. Try again.';
      });
    }
  }

  Future<void> _restore() async {
    setState(() => _isLoading = true);
    final success =
        await ref.read(entitlementProvider.notifier).restore();
    if (success && mounted) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isLoading = false;
        _error     = 'Nothing to restore.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color:        AppColors.cardSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border:       Border(
          top: BorderSide(color: AppColors.bloodRed, width: 0.5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        28, 28, 28,
        MediaQuery.of(context).padding.bottom + 28,
      ),
      child: Column(
        mainAxisSize:       MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Handle ──────────────────────────────────────────────────────
          Center(
            child: Container(
              width:  40, height: 3,
              decoration: BoxDecoration(
                color:        AppColors.ashGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'UNLOCK\nTHE VAULT',
            style: GoogleFonts.cinzel(
              fontSize:   32,
              fontWeight: FontWeight.w700,
              height:     1.1,
              color:      Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          Container(width: 40, height: 1, color: AppColors.bloodRed),

          const SizedBox(height: 16),

          Text(
            'Every nightmare ever published.\n'
            'Waiting for you in the dark.',
            style: GoogleFonts.lora(
              fontSize:  14,
              height:    1.6,
              color:     AppColors.mutedText,
              fontStyle: FontStyle.italic,
            ),
          ),

          const SizedBox(height: 32),

          // ── Feature list ─────────────────────────────────────────────────
          ...[
            'Full story vault — every nightmare ever published',
            'Morning & night stories the moment they drop',
            'Offline reading and listening',
            'Cancel anytime',
          ].map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(Icons.check_rounded,
                      color: AppColors.bloodRed, size: 14),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      f,
                      style: GoogleFonts.inter(
                          fontSize: 12, color: AppColors.mutedText),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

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
            // ── Purchase button ───────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: _purchase,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color:        AppColors.bloodRed,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      'UNLOCK FOR \$6.99 / MONTH',
                      style: GoogleFonts.inter(
                        fontSize:   11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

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

          if (_error != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Text(
                _error!,
                style: GoogleFonts.inter(
                    fontSize: 11, color: AppColors.bloodRed),
              ),
            ),
          ],
        ],
      ),
    );
  }
}