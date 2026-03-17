import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/story_model.dart';
import 'chapter_divider.dart';

class StoryBody extends StatelessWidget {
  final StoryModel       story;
  final ScrollController scrollController;
  final String           formattedDate;

  const StoryBody({
    super.key,
    required this.story,
    required this.scrollController,
    required this.formattedDate,
  });

  List<String> get _paragraphs => story.bodyText
      .split('\n\n')
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    final paragraphs = _paragraphs;

    return ListView.builder(
      controller:  scrollController,
      physics:     const BouncingScrollPhysics(),
      padding: EdgeInsets.only(
        top:    MediaQuery.of(context).padding.top + kToolbarHeight + 16,
        left:   AppConstants.readingHorizPad,
        right:  AppConstants.readingHorizPad,
        bottom: 32,
      ),
      itemCount:   paragraphs.length + 1,
      itemBuilder: (context, index) {

        // ── Hero header block ──────────────────────────────────────
        if (index == 0) return _HeaderBlock(
          story:         story,
          formattedDate: formattedDate,
        );

        final paraIndex     = index - 1;
        final text          = paragraphs[paraIndex];
        final insertDivider = paraIndex > 0 && paraIndex % 3 == 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (insertDivider) const ChapterDivider(),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                text,
                style: GoogleFonts.lora(          // ← upgraded to Lora
                  fontSize:      17,
                  fontWeight:    FontWeight.w400,
                  height:        1.6,              // ← spec: 1.5–1.6
                  letterSpacing: 0.2,
                  color:         Colors.grey[300], // ← spec: off-white
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Header block ──────────────────────────────────────────────────────────────

class _HeaderBlock extends StatelessWidget {
  final StoryModel story;
  final String     formattedDate;

  const _HeaderBlock({
    required this.story,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Slot pill ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border:       Border.all(color: AppColors.bloodRed, width: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              story.isMorningStory ? 'MORNING STORY' : 'NIGHT STORY',
              style: GoogleFonts.inter(
                fontSize:   8,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
                color:      AppColors.bloodRed,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Title — Cinzel ─────────────────────────────────────────
          Text(
            story.title,
            style: GoogleFonts.cinzel(             // ← Cinzel upgrade
              fontSize:   28,
              fontWeight: FontWeight.w700,
              height:     1.2,
              letterSpacing: 0.5,
              color:      Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          // ── Subtitle ───────────────────────────────────────────────
          Text(
            story.subtitle,
            style: GoogleFonts.lora(
              fontSize:   15,
              fontWeight: FontWeight.w400,
              fontStyle:  FontStyle.italic,
              color:      AppColors.mutedText,
            ),
          ),

          const SizedBox(height: 16),

          // ── Metadata row: author + read time + date ────────────────
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size:  13,
                color: AppColors.dimText,
              ),
              const SizedBox(width: 4),
              Text(
                story.author,
                style: GoogleFonts.inter(
                  fontSize:   10,
                  letterSpacing: 1,
                  color:      AppColors.dimText,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.schedule_rounded,
                size:  13,
                color: AppColors.dimText,
              ),
              const SizedBox(width: 4),
              Text(
                '${story.readTimeMinutes} min read',
                style: GoogleFonts.inter(
                  fontSize:   10,
                  letterSpacing: 1,
                  color:      AppColors.dimText,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                formattedDate,
                style: GoogleFonts.inter(
                  fontSize:   10,
                  letterSpacing: 0.5,
                  color:      AppColors.dimText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Blood-red divider ──────────────────────────────────────
          Container(
            height: 0.5,
            color:  AppColors.bloodRed,
          ),

          const SizedBox(height: 28),
        ],
      ),
    );
  }
}