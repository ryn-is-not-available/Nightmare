import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  String get _formattedDate {
    final now = DateTime.now();
    const months = [
      'JANUARY','FEBRUARY','MARCH','APRIL','MAY','JUNE',
      'JULY','AUGUST','SEPTEMBER','OCTOBER','NOVEMBER','DECEMBER'
    ];
    const days = [
      'MONDAY','TUESDAY','WEDNESDAY','THURSDAY',
      'FRIDAY','SATURDAY','SUNDAY'
    ];
    // DateTime weekday: 1=Mon … 7=Sun
    final dayName   = days[now.weekday - 1];
    final monthName = months[now.month - 1];
    return '$dayName, $monthName ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // ── Date label ────────────────────────────────────────────────
        Text(
          _formattedDate,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 3,
            color: AppColors.mutedText,
          ),
        ),

        const SizedBox(height: 12),

        // ── App wordmark ──────────────────────────────────────────────
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'NIGHTMARE',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 34,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 8,
                  color: AppColors.offWhite,
                ),
              ),
              TextSpan(
                text: '  DAILY',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 34,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 8,
                  color: AppColors.bloodRed,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // ── Thin separator ────────────────────────────────────────────
        Container(
          height: 0.5,
          color: AppColors.cardBorder,
        ),

        const SizedBox(height: 6),

        // ── Tagline ───────────────────────────────────────────────────
        Text(
          'TWO STORIES. ONE DAWN. ONE DUSK.',
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w400,
            letterSpacing: 2.5,
            color: AppColors.dimText,
          ),
        ),
      ],
    );
  }
}