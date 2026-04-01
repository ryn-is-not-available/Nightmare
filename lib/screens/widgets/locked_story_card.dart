import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

class LockedStoryCard extends StatelessWidget {
  final bool isMorning;
  const LockedStoryCard({super.key, required this.isMorning});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140, 
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.void_black,
        // FIXED: Removed the unnecessary null check since cardBorder is always present
        border: Border.all(color: AppColors.cardBorder, width: 0.5), 
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline,
            color: AppColors.dimText,
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            isMorning ? 'UNLOCKS AT DAWN' : 'UNLOCKS AT DUSK',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 4.0,
              color: AppColors.dimText,
            ),
          ),
        ],
      ),
    );
  }
}