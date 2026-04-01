import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nightmare_daily/core/theme/app_colors.dart';
import 'package:nightmare_daily/core/constants/app_constants.dart';
import 'package:nightmare_daily/providers/license_provider.dart';
import 'package:nightmare_daily/services/whop_service.dart';
/// Shown when a free user taps a locked vault story.
/// Two paths: enter existing key OR go subscribe on Whop.
class LicenseScreen extends ConsumerStatefulWidget {
  const LicenseScreen({super.key});

  /// Show as a bottom sheet
  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context:            context,
      isScrollControlled: true,
      backgroundColor:    Colors.transparent,
      builder:            (_) => const LicenseScreen(),
    );
    return result ?? false;
  }

  @override
  ConsumerState<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends ConsumerState<LicenseScreen> {
  final _keyController  = TextEditingController();
  final _focusNode      = FocusNode();
  bool  _showKeyEntry   = false;
  bool  _isLoading      = false;
  String? _errorMessage;

  @override
  void dispose() {
    _keyController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _openWhop() async {
    final uri = Uri.parse(WhopService.checkoutUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _activate() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      setState(() => _errorMessage = 'Please enter your license key.');
      return;
    }

    setState(() {
      _isLoading    = true;
      _errorMessage = null;
    });

    final result = await ref
        .read(licenseProvider.notifier)
        .activateLicense(key);

    if (!mounted) return;

    switch (result) {
      case LicenseActivationResult.success:
        Navigator.of(context).pop(true);
        break;
      case LicenseActivationResult.invalid:
        setState(() {
          _isLoading    = false;
          _errorMessage = ref
              .read(licenseProvider)
              .valueOrNull
              ?.errorMessage ??
              'Invalid license key.';
        });
        break;
      case LicenseActivationResult.networkError:
        setState(() {
          _isLoading    = false;
          _errorMessage = 'No internet. Check your connection.';
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color:        AppColors.cardSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(color: AppColors.bloodRed, width: 0.5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        28, 20, 28,
        MediaQuery.of(context).padding.bottom + 28,
      ),
      child: Column(
        mainAxisSize:       MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Handle ────────────────────────────────────────────────────────
          Center(
            child: Container(
              width: 40, height: 3,
              decoration: BoxDecoration(
                color:        AppColors.ashGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ── Title ─────────────────────────────────────────────────────────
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
            'Three days free. Then \$6.99/month.\n'
            'Cancel anytime.',
            style: GoogleFonts.lora(
              fontSize:  14,
              height:    1.6,
              color:     AppColors.mutedText,
              fontStyle: FontStyle.italic,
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
          else if (!_showKeyEntry) ...[

            // ── Primary CTA — Subscribe ────────────────────────────────────
            _ActionButton(
              label:  'UNLOCK THE VAULT — \$6.99/MO',
              filled: true,
              onTap:  _openWhop,
            ),

            const SizedBox(height: 12),

            // ── Secondary — Already subscribed ────────────────────────────
            _ActionButton(
              label:  'I ALREADY HAVE A KEY',
              filled: false,
              onTap:  () => setState(() => _showKeyEntry = true),
            ),

          ] else ...[

            // ── Key entry ─────────────────────────────────────────────────
            Text(
              'ENTER YOUR LICENSE KEY',
              style: GoogleFonts.inter(
                fontSize:      9,
                letterSpacing: 3,
                color:         AppColors.dimText,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: _errorMessage != null
                      ? AppColors.bloodRed
                      : AppColors.cardBorder,
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(
                    AppConstants.cardBorderRadius),
              ),
              child: TextField(
                controller:  _keyController,
                focusNode:   _focusNode,
                autofocus:   true,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color:    AppColors.offWhite,
                  letterSpacing: 1,
                ),
                decoration: InputDecoration(
                  hintText:        'Paste your key here',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 13,
                    color:    AppColors.dimText,
                  ),
                  border:          InputBorder.none,
                  contentPadding:  const EdgeInsets.all(16),
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.content_paste_rounded,
                      color: AppColors.mutedText,
                      size:  18,
                    ),
                    onPressed: () async {
                      final data = await Clipboard.getData('text/plain');
                      if (data?.text != null) {
                        _keyController.text = data!.text!;
                      }
                    },
                  ),
                ),
                onSubmitted: (_) => _activate(),
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color:    AppColors.bloodRed,
                ),
              ),
            ],

            const SizedBox(height: 16),

            _ActionButton(
              label:  'ACTIVATE',
              filled: true,
              onTap:  _activate,
            ),

            const SizedBox(height: 10),

            _ActionButton(
              label:  'SUBSCRIBE INSTEAD',
              filled: false,
              onTap:  () => setState(() {
                _showKeyEntry = false;
                _errorMessage = null;
              }),
            ),
          ],

          const SizedBox(height: 16),

          // ── Fine print ────────────────────────────────────────────────────
          Center(
            child: Text(
              '3-day free trial · Cancel anytime · No hidden fees',
              style: GoogleFonts.inter(
                fontSize:      9,
                letterSpacing: 1,
                color:         AppColors.dimText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action button ─────────────────────────────────────────────────────────────

class _ActionButton extends StatefulWidget {
  final String       label;
  final bool         filled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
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
                letterSpacing: 2,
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