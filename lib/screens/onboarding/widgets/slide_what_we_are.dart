import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class SlideWhatWeAre extends StatelessWidget {
  final VoidCallback onNext;
  const SlideWhatWeAre({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onNext,
      child: Container(
        color: AppColors.void_black,
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment:  MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              'NIGHTMARE\nDAILY',
              style: GoogleFonts.cinzel(
                fontSize:   42,
                fontWeight: FontWeight.w700,
                height:     1.1,
                color:      Colors.white,
                letterSpacing: 3,
              ),
            ),

            const SizedBox(height: 8),

            Container(width: 60, height: 1, color: AppColors.bloodRed),

            const SizedBox(height: 32),

            _FeatureRow(
              icon:  Icons.wb_twilight_rounded,
              title: 'A story at dawn.',
              body:  'Every morning, a new nightmare waits '
                     'to start your day with dread.',
            ),

            const SizedBox(height: 24),

            _FeatureRow(
              icon:  Icons.nightlight_round,
              title: 'A story at dusk.',
              body:  'Every night, another tale to haunt '
                     'you before you close your eyes.',
            ),

            const SizedBox(height: 24),

            _FeatureRow(
              icon:  Icons.headphones_rounded,
              title: 'Read or listen.',
              body:  'Full narration included. Play it '
                     'in the dark. We dare you.',
            ),

            const SizedBox(height: 56),

            Row(
              children: [
                Text(
                  'TAP TO CONTINUE',
                  style: GoogleFonts.inter(
                    fontSize:   9,
                    letterSpacing: 3,
                    color:      AppColors.dimText,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward,
                  color: AppColors.dimText,
                  size:  12,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String   title;
  final String   body;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.bloodRed, size: 20),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.cinzel(
                  fontSize:   14,
                  fontWeight: FontWeight.w600,
                  color:      Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: GoogleFonts.lora(
                  fontSize:   13,
                  fontWeight: FontWeight.w300,
                  height:     1.6,
                  color:      AppColors.mutedText,
                  fontStyle:  FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}