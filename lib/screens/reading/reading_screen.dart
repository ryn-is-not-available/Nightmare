import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../models/story_model.dart';
import '../../providers/audio_provider.dart';
import 'widgets/story_body.dart';
import 'widgets/audio_bar.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  final StoryModel story;
  const ReadingScreen({super.key, required this.story});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _headerVisible = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Load audio after the first frame so the provider is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(audioServiceProvider.notifier)
          .loadStory(widget.story.audioUrl);
    });
  }

  void _onScroll() {
    final shouldHide = _scrollController.offset > 60;
    if (shouldHide != !_headerVisible) {
      setState(() => _headerVisible = !shouldHide);
    }
  }

  Future<void> _onBack() async {
    // Stop cleanly — autoDispose handles the full player.dispose()
    await ref.read(audioServiceProvider.notifier).stop();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Intercept Android back gesture / button
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _onBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.void_black,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: AnimatedOpacity(
            opacity:  _headerVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.mutedText, size: 18),
                onPressed: _onBack,
              ),
              title: Text(
                widget.story.isMorningStory ? 'MORNING STORY' : 'NIGHT STORY',
                style: GoogleFonts.inter(
                    fontSize: 10, letterSpacing: 3, color: AppColors.dimText),
              ),
              centerTitle: true,
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: StoryBody(
                story:            widget.story,
                scrollController: _scrollController,
              ),
            ),
            const AudioBar(),
          ],
        ),
      ),
    );
  }
}