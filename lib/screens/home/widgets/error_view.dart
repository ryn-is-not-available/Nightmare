import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../providers/story_provider.dart';

class ErrorView extends StatelessWidget {
  final DailyStoriesErrorType type;
  final String                message;
  final VoidCallback          onRetry;

  const ErrorView({
    super.key,
    required this.type,
    required this.message,
    required this.onRetry,
  });

  // ── Copy per error type ───────────────────────────────────────────────────

  IconData get _icon => switch (type) {
        DailyStoriesErrorType.noInternet  => Icons.wifi_off_rounded,
        DailyStoriesErrorType.serverError => Icons.cloud_off_rounded,
        DailyStoriesErrorType.parseError  => Icons.broken_image_outlined,
        DailyStoriesErrorType.notFound    => Icons.hourglass_empty_rounded,
        DailyStoriesErrorType.unknown     => Icons.error_outline_rounded,
      };

  String get _headline => switch (type) {
        DailyStoriesErrorType.noInternet  => 'YOU ARE OFFLINE',
        DailyStoriesErrorType.serverError => 'SERVER UNREACHABLE',
        DailyStoriesErrorType.parseError  => 'CORRUPTED TRANSMISSION',
        DailyStoriesErrorType.notFound    => 'NOT YET',
        DailyStoriesErrorType.unknown     => 'SOMETHING WENT WRONG',
      };

  String get _flavourText => switch (type) {
        DailyStoriesErrorType.noInternet =>
          'The stories are waiting, but the signal is dead.\n'
          'Check your connection and tap Retry.',
        DailyStoriesErrorType.serverError =>
          'Our servers are silent tonight.\n'
          'They will speak again shortly.',
        DailyStoriesErrorType.parseError =>
          'The transmission arrived corrupted.\n'
          'This should not happen. Try again.',
        DailyStoriesErrorType.notFound =>
          "Tonight's stories have not been published yet.\n"
          'Return at dawn. They will be here.',
        DailyStoriesErrorType.unknown =>
          'An unknown darkness intervened.\n'
          'Tap below to try once more.',
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.screenPadding,
        vertical:   48,
      ),
      child: Column(
        children: [

          // ── Icon in a faint blood-red circle ─────────────────────────────
          Container(
            width:  72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.glowRed,
              border: Border.all(color: AppColors.bloodRed, width: 0.5),
            ),
            child: Icon(_icon, color: AppColors.bloodRed, size: 30),
          ),

          const SizedBox(height: 24),

          // ── Headline ──────────────────────────────────────────────────────
          Text(
            _headline,
            style: GoogleFonts.inter(
              fontSize:   10,
              fontWeight: FontWeight.w600,
              letterSpacing: 3.5,
              color:      AppColors.mutedText,
            ),
          ),

          const SizedBox(height: 16),

          // ── Flavour copy ──────────────────────────────────────────────────
          Text(
            _flavourText,
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              fontSize:   14,
              fontWeight: FontWeight.w300,
              height:     1.75,
              color:      AppColors.dimText,
            ),
          ),

          // ── Technical detail (collapsed, muted) ───────────────────────────
          if (message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize:   10,
                height:     1.5,
                color:      AppColors.dimText,
                letterSpacing: 0.3,
              ),
            ),
          ],

          const SizedBox(height: 36),

          // ── Retry button ──────────────────────────────────────────────────
          _RetryButton(onTap: onRetry),
        ],
      ),
    );
  }
}

// ── Retry button with press animation ────────────────────────────────────────

class _RetryButton extends StatefulWidget {
  final VoidCallback onTap;
  const _RetryButton({required this.onTap});

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: ()  => setState(() => _pressed = false),
      child: AnimatedScale(
        scale:    _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          decoration: BoxDecoration(
            color:  _pressed ? AppColors.bloodRed : Colors.transparent,
            border: Border.all(color: AppColors.bloodRed, width: 0.5),
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          ),
          child: Text(
            'RETRY',
            style: GoogleFonts.inter(
              fontSize:   10,
              fontWeight: FontWeight.w600,
              letterSpacing: 4,
              color: _pressed ? AppColors.offWhite : AppColors.bloodRed,
            ),
          ),
        ),
      ),
    );
  }
}