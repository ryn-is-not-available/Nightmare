import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/story_provider.dart';
import 'widgets/header_widget.dart';
import 'widgets/story_card.dart';
import 'widgets/loading_shimmer.dart';
import 'widgets/error_view.dart';
import 'widgets/archive_section.dart';
import 'widgets/streak_widget.dart';
import '../widgets/locked_story_card.dart'; 
import '../../services/push_notification_service.dart'; // 🔥 FIX: Added this import

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(dailyStoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.void_black,
      
      // 🔥 FIX: Added a Floating Action Button to trigger the web popup manually!
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red[900], 
        onPressed: () async {
          debugPrint("Button Clicked: Forcing permission request!");
          await PushNotificationService.instance.initialize();
        },
        child: const Icon(Icons.notifications_active, color: Colors.white),
      ),

      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [

            // ── Header ───────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPadding,
                AppConstants.sectionSpacing,
                AppConstants.screenPadding,
                0,
              ),
              sliver: const SliverToBoxAdapter(child: HeaderWidget()),
            ),

            // ── Today's Stories label ─────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPadding,
                AppConstants.sectionSpacing,
                AppConstants.screenPadding,
                12,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(
                  "TODAY'S STORIES",
                  style: GoogleFonts.inter(
                    fontSize:   9,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.5,
                    color:      AppColors.dimText,
                  ),
                ),
              ),
            ),

            // ── Streak counter ────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPadding,
                0,
                AppConstants.screenPadding,
                16,
              ),
              sliver: const SliverToBoxAdapter(
                child: StreakWidget(),
              ),
            ),

            // ── Today's story cards ───────────────────────────────────────
            storiesAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: LoadingShimmer(),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: ErrorView(
                  type:    DailyStoriesErrorType.unknown,
                  message: e.toString(),
                  onRetry: () => ref
                      .read(dailyStoriesProvider.notifier)
                      .refresh(),
                ),
              ),
              data: (state) => switch (state) {
                DailyStoriesLoading() => const SliverToBoxAdapter(
                    child: LoadingShimmer(),
                  ),
                DailyStoriesError(:final type, :final message) =>
                  SliverToBoxAdapter(
                    child: ErrorView(
                      type:    type,
                      message: message,
                      onRetry: () => ref
                          .read(dailyStoriesProvider.notifier)
                          .refresh(),
                    ),
                  ),
                DailyStoriesLoaded(:final morning, :final night) =>
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.screenPadding,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (morning != null)
                          StoryCard(story: morning)
                        else
                          const LockedStoryCard(isMorning: true),
                          
                        const SizedBox(height: 16),
                        
                        if (night != null)
                          StoryCard(story: night)
                        else
                          const LockedStoryCard(isMorning: false),
                      ]),
                    ),
                  ),
              },
            ),

            // ── Vault divider ─────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPadding,
                AppConstants.sectionSpacing,
                AppConstants.screenPadding,
                16,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(height: 0.5, color: AppColors.cardBorder),
              ),
            ),

            // ── Archive section ───────────────────────────────────────────
            const ArchiveSection(),

            // ── Footer ────────────────────────────────────────────────────
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 32),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: Text(
                    'NEW STORIES ARRIVE AT DAWN & DUSK',
                    style: GoogleFonts.inter(
                      fontSize:   8,
                      letterSpacing: 2.5,
                      color:      AppColors.dimText,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}