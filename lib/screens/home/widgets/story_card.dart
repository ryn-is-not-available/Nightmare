import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/story_model.dart';
import '../../reading/reading_screen.dart';
import '../../../shared/widgets/fade_page_route.dart';

class StoryCard extends StatefulWidget {
  final StoryModel story;
  const StoryCard({super.key, required this.story});

  @override
  State<StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<StoryCard> {
  bool _pressed = false;

  String get _slotLabel =>
      widget.story.isMorningStory ? 'MORNING STORY' : 'NIGHT STORY';

  IconData get _slotIcon => widget.story.isMorningStory
      ? Icons.wb_twilight_rounded
      : Icons.nightlight_round;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) => setState(() => _pressed = false),
      onTapCancel: ()  => setState(() => _pressed = false),
      onTap: () => Navigator.of(context).push(
        FadePageRoute(page: ReadingScreen(story: widget.story)),
      ),
      child: AnimatedScale(
        scale:    _pressed ? 0.975 : 1.0,
        duration: AppConstants.fadeShort,
        curve:    Curves.easeOut,
        child: AnimatedContainer(
          duration: AppConstants.fadeShort,
          decoration: BoxDecoration(
            color:        AppColors.cardSurface,
            border:       Border.all(
              color: _pressed ? AppColors.bloodRed : AppColors.cardBorder,
              width: AppConstants.cardBorderWidth,
            ),
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Slot bar ────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                        color: AppColors.cardBorder, width: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(_slotIcon, color: AppColors.bloodRed, size: 12),
                    const SizedBox(width: 8),
                    Text(
                      _slotLabel,
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
                        color: AppColors.bloodRed,
                      ),
                    ),
                    const Spacer(),
                    if (widget.story.isAudioDownloaded)
                      Row(children: [
                        const Icon(Icons.download_done_rounded,
                            color: AppColors.mutedText, size: 11),
                        const SizedBox(width: 4),
                        Text(
                          'READY',
                          style: GoogleFonts.inter(
                              fontSize: 8,
                              letterSpacing: 2,
                              color: AppColors.mutedText),
                        ),
                      ]),
                  ],
                ),
              ),

              // ── Body ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(AppConstants.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.story.title,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        height: 1.2,
                        color: AppColors.offWhite,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.story.subtitle,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                        height: 0.5, width: 40, color: AppColors.bloodRed),
                    const SizedBox(height: 16),
                    Text(
                      widget.story.teaser,           // ← updated field name
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.merriweather(
                        fontSize: 13,
                        fontWeight: FontWeight.w300,
                        height: 1.8,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 11, color: AppColors.dimText),
                        const SizedBox(width: 5),
                        Text(
                          '${widget.story.readTimeMinutes} MIN READ',
                          style: GoogleFonts.inter(
                              fontSize: 9,
                              letterSpacing: 2,
                              color: AppColors.dimText),
                        ),
                        const Spacer(),
                        Text(
                          'READ NOW  →',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.5,
                            color: AppColors.bloodRed,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}