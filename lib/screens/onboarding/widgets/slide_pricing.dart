import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class SlidePricing extends StatelessWidget {
  final VoidCallback onNext;
  const SlidePricing({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onNext,
      child: Container(
        color:   AppColors.void_black,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment:  MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              'Choose your\ndarkness.',
              style: GoogleFonts.cinzel(
                fontSize:   36,
                fontWeight: FontWeight.w700,
                height:     1.15,
                color:      Colors.white,
              ),
            ),

            const SizedBox(height: 36),

            // ── Free tier ─────────────────────────────────────────────────
            _PricingCard(
              label:    'FREE',
              price:    '\$0',
              period:   'forever',
              color:    AppColors.ashGrey,
              features: const [
                "Today's morning story",
                "Today's night story",
                'Offline reading',
              ],
              locked: const [
                'Full audio narration',
                'Story vault (older than 24hrs)',
              ],
            ),

            const SizedBox(height: 16),

            // ── Premium tier ──────────────────────────────────────────────
            _PricingCard(
              label:    'PREMIUM',
              price:    '\$6.99',
              period:   'per month',
              color:    AppColors.bloodRed,
              features: const [
                'Everything in Free',
                'Full audio narration',
                'Full Vault — every nightmare, unlocked forever',
                'New stories the moment they drop',
              ],
              locked:    const [],
              highlight: true,
            ),

            const SizedBox(height: 32),

            // ── 3 day trial callout ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                    color: AppColors.bloodRed.withOpacity(0.3),
                    width: 0.5),
                borderRadius: BorderRadius.circular(4),
                color: AppColors.bloodRed.withOpacity(0.05),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.bloodRed,
                    size:  14,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '3-day free trial included. '
                      'Cancel anytime before it ends.',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        height:   1.5,
                        color:    AppColors.mutedText,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 36),

            Row(
              children: [
                Text(
                  'TAP TO CONTINUE',
                  style: GoogleFonts.inter(
                    fontSize:      9,
                    letterSpacing: 3,
                    color:         AppColors.dimText,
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

class _PricingCard extends StatelessWidget {
  final String       label;
  final String       price;
  final String       period;
  final Color        color;
  final List<String> features;
  final List<String> locked;
  final bool         highlight;

  const _PricingCard({
    required this.label,
    required this.price,
    required this.period,
    required this.color,
    required this.features,
    required this.locked,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        highlight
            ? AppColors.bloodRed.withOpacity(0.08)
            : AppColors.cardSurface,
        border:       Border.all(
            color: color, width: highlight ? 1 : 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize:      9,
                  fontWeight:    FontWeight.w700,
                  letterSpacing: 3,
                  color:         color,
                ),
              ),
              const Spacer(),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: price,
                      style: GoogleFonts.cinzel(
                        fontSize:   20,
                        fontWeight: FontWeight.w700,
                        color:      Colors.white,
                      ),
                    ),
                    TextSpan(
                      text: ' / $period',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color:    AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...features.map((f) => _Row(text: f, locked: false)),
          ...locked.map((f)   => _Row(text: f, locked: true)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String text;
  final bool   locked;

  const _Row({required this.text, required this.locked});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            locked
                ? Icons.lock_outline_rounded
                : Icons.check_rounded,
            size:  12,
            color: locked ? AppColors.dimText : AppColors.bloodRed,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize:   11,
                color:      locked
                    ? AppColors.dimText
                    : AppColors.mutedText,
                decoration: locked
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: AppColors.dimText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
