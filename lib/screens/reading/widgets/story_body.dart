import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/story_model.dart';
import 'chapter_divider.dart';

class StoryBody extends StatelessWidget {
  final StoryModel       story;
  final ScrollController scrollController;

  const StoryBody({
    super.key,
    required this.story,
    required this.scrollController,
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
      controller: scrollController,
      physics:    const BouncingScrollPhysics(),
      padding: EdgeInsets.only(
        top:    MediaQuery.of(context).padding.top + kToolbarHeight + 24,
        left:   AppConstants.readingHorizPad,
        right:  AppConstants.readingHorizPad,
        bottom: 32,
      ),
      itemCount: paragraphs.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: 0.3,
                    color: AppColors.offWhite,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  story.subtitle,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    fontStyle: FontStyle.italic,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 20),
                Container(height: 0.5, width: 48, color: AppColors.bloodRed),
              ],
            ),
          );
        }

        final paraIndex    = index - 1;
        final text         = paragraphs[paraIndex];
        final insertDivider = paraIndex > 0 && paraIndex % 3 == 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (insertDivider) const ChapterDivider(),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                text,
                style: GoogleFonts.merriweather(
                  fontSize:    16,
                  fontWeight:  FontWeight.w300,
                  height:      AppConstants.bodyLineHeight,
                  letterSpacing: 0.15,
                  color:       AppColors.offWhite,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}