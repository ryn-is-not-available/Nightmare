import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/story_model.dart';
import '../../../providers/archive_provider.dart';
import '../../../providers/license_provider.dart';
import '../../../screens/onboarding/license/license_screen.dart';
import '../../../screens/reading/reading_screen.dart';
import '../../../shared/widgets/fade_page_route.dart';

class ArchiveSection extends ConsumerWidget {
  const ArchiveSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archiveAsync = ref.watch(archiveProvider);
    
    // ── Use license provider instead of RevenueCat entitlement ────────────
    final licenseAsync = ref.watch(licenseProvider);
    final licenseState = licenseAsync.valueOrNull;

    // Wait for license check before rendering.
    // Showing shimmer prevents premium users from ever seeing lock icons.
    if (licenseState == null || licenseState.isLoading) {
      return const _ArchiveShimmer();
    }

    final isPremium = licenseState.isPremium;

    return archiveAsync.when(
      loading: () => const _ArchiveShimmer(),
      error:   (e, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      data: (state) => switch (state) {
        ArchiveLoading() => const _ArchiveShimmer(),
        ArchiveEmpty()   => const SliverToBoxAdapter(child: SizedBox.shrink()),
        ArchiveError()   => const SliverToBoxAdapter(child: SizedBox.shrink()),
        ArchiveLoaded(:final days) => _ArchiveList(
            days:      days,
            isPremium: isPremium,
          ),
      },
    );
  }                                                      // ← closing build()
}                                                          // ← closing ArchiveSection

// ── Archive list ──────────────────────────────────────────────────────────────

class _ArchiveList extends StatelessWidget {
  // FIXED: Added question marks here to accept nullable stories!
  final List<({StoryModel? morning, StoryModel? night})> days;
  final bool isPremium;

  const _ArchiveList({required this.days, required this.isPremium});

  String _formatDate(String dateKey) {
    if (dateKey.isEmpty) return '';
    final parts = dateKey.split('-');
    if (parts.length != 3) return dateKey;
    final dt = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.screenPadding),
      sliver: SliverList(
        delegate: SliverChildListDelegate([

          // ── Section header ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Text(
                  'THE VAULT',
                  style: GoogleFonts.inter(
                    fontSize:      9,
                    fontWeight:    FontWeight.w500,
                    letterSpacing: 3.5,
                    color:         AppColors.dimText,
                  ),
                ),
                const SizedBox(width: 10),
                if (!isPremium) ...[
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.bloodRed,
                    size:  11,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'PREMIUM',
                    style: GoogleFonts.inter(
                      fontSize:      8,
                      letterSpacing: 2,
                      color:         AppColors.bloodRed,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ── One row per archived day ────────────────────────────────────
          ...days.map((day) {
            // Safely grab the date from whichever story actually exists
            final dateKey = day.morning?.date ?? day.night?.date ?? '';
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _DayRow(
                morning:   day.morning,
                night:     day.night,
                isPremium: isPremium,
                dateLabel: _formatDate(dateKey),
              ),
            );
          }),

          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}

// ── One day row ───────────────────────────────────────────────────────────────

class _DayRow extends StatelessWidget {
  // FIXED: Allowing nulls in the row configuration
  final StoryModel? morning;
  final StoryModel? night;
  final bool        isPremium;
  final String      dateLabel;

  const _DayRow({
    required this.morning,
    required this.night,
    required this.isPremium,
    required this.dateLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            dateLabel,
            style: GoogleFonts.inter(
              fontSize:      9,
              letterSpacing: 2,
              color:         AppColors.dimText,
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              // FIXED: If morning is missing, show an empty invisible box to hold layout space
              child: morning != null 
                  ? _ArchiveCard(story: morning!, isPremium: isPremium)
                  : const SizedBox(),
            ),
            const SizedBox(width: 10),
            Expanded(
              // FIXED: Same safe-check for the night story
              child: night != null 
                  ? _ArchiveCard(story: night!, isPremium: isPremium)
                  : const SizedBox(),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Individual archive card ───────────────────────────────────────────────────

class _ArchiveCard extends StatefulWidget {
  final StoryModel story;
  final bool       isPremium;

  const _ArchiveCard({required this.story, required this.isPremium});

  @override
  State<_ArchiveCard> createState() => _ArchiveCardState();
}

class _ArchiveCardState extends State<_ArchiveCard> {
  bool _pressed = false;

  void _onTap(BuildContext context) {
    if (!widget.isPremium) {
      LicenseScreen.show(context);
      return;
    }
    Navigator.of(context).push(
      FadePageRoute(page: ReadingScreen(story: widget.story)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) { setState(() => _pressed = false); _onTap(context); },
      onTapCancel: ()  => setState(() => _pressed = false),
      child: AnimatedScale(
        scale:    _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color:        AppColors.cardSurface,
            border: Border.all(
              color: _pressed && widget.isPremium
                  ? AppColors.bloodRed
                  : AppColors.cardBorder,
              width: 0.5,
            ),
            borderRadius: BorderRadius.circular(
                AppConstants.cardBorderRadius),
          ),
          child: Stack(
            children: [

              // ── Card content ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      widget.story.isMorningStory ? 'DAWN' : 'DUSK',
                      style: GoogleFonts.inter(
                        fontSize:      7,
                        fontWeight:    FontWeight.w600,
                        letterSpacing: 2.5,
                        color:         AppColors.bloodRed,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      widget.story.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize:   15,
                        fontWeight: FontWeight.w600,
                        height:     1.2,
                        color:      widget.isPremium
                            ? AppColors.offWhite
                            : AppColors.dimText,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${widget.story.readTimeMinutes} min',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color:    AppColors.dimText,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Lock overlay for free users ──────────────────────────────
              if (!widget.isPremium)
                Positioned(
                  top:   10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color:  AppColors.bloodRed.withOpacity(0.15),
                      shape:  BoxShape.circle,
                      border: Border.all(
                          color: AppColors.bloodRed, width: 0.5),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.bloodRed,
                      size:  10,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Loading shimmer ───────────────────────────────────────────────────────────

class _ArchiveShimmer extends StatefulWidget {
  const _ArchiveShimmer();

  @override
  State<_ArchiveShimmer> createState() => _ArchiveShimmerState();
}

class _ArchiveShimmerState extends State<_ArchiveShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _fade = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.screenPadding),
      sliver: SliverToBoxAdapter(
        child: AnimatedBuilder(
          animation: _fade,
          builder: (_, __) => Opacity(
            opacity: _fade.value,
            child: Column(
              children: List.generate(3, (_) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(child: _shimmerCard()),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmerCard()),
                  ],
                ),
              )),
            ),
          ),
        ),
      ),
    );
  }

  Widget _shimmerCard() => Container(
    height: 110,
    decoration: BoxDecoration(
      color:        AppColors.cardSurface,
      border:       Border.all(color: AppColors.cardBorder, width: 0.5),
      borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
    ),
  );
}