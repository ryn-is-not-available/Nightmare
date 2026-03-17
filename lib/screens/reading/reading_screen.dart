import 'package:flutter/material.dart';
import 'package:flutter/services.dart';                        
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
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

class _ReadingScreenState extends ConsumerState<ReadingScreen>
    with SingleTickerProviderStateMixin {

  final ScrollController _scrollController = ScrollController();

  // ── Progress bar ───────────────────────────────────────────────────────────
  double _readProgress = 0.0;

  // ── Fade-in animation ──────────────────────────────────────────────────────
  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();

    // ── Fix 2: Hide status bar for immersive reading ───────────────────────
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Fade in over 1.5 seconds on load
    _fadeCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeCtrl,
      curve:  Curves.easeIn,
    );
    _fadeCtrl.forward();

    _scrollController.addListener(_onScroll);

    // ── Fix 1: Only load/prepare the audio source — do NOT auto-play ──────
    // The user must tap the play button. Audio will not start on its own.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(audioServiceProvider.notifier)
          .loadStory(
            widget.story.audioUrl,
            title: widget.story.title,
            author: widget.story.author,
            imageUrl: 'https://images.unsplash.com/photo-1505635552518-3448ff116af3?q=80&w=1000&auto=format&fit=crop',
            storyId:  widget.story.id,
          );
    });
  }

  void _onScroll() {
    final pos     = _scrollController.position;
    final max     = pos.maxScrollExtent;
    final current = pos.pixels;
    if (max <= 0) return;
    setState(() {
      _readProgress = (current / max).clamp(0.0, 1.0);
    });
  }

  Future<void> _onBack() async {
    // ── Pop immediately — never make the user wait for audio cleanup ────────
    // Stop is fire-and-forget AFTER navigation. The autoDispose on the
    // provider handles full cleanup once the screen leaves the tree.
    if (mounted) Navigator.of(context).pop();

    // Stop and save position after navigation — user is already gone
    await ref.read(audioServiceProvider.notifier).stop();
  }

  @override
  void dispose() {
    // ── Fix 2: Restore status bar + nav bar when leaving reading screen ────
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    _fadeCtrl.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  // ── Formatted date ─────────────────────────────────────────────────────────
  String get _formattedDate {
    final parts = widget.story.date.split('-');
    if (parts.length != 3) return widget.story.date;
    final dt = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    const months = [
      'January',   'February', 'March',    'April',
      'May',       'June',     'July',     'August',
      'September', 'October',  'November', 'December'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _onBack();
      },
      child: Scaffold(
        backgroundColor:        const Color(0xFF000000),
        extendBodyBehindAppBar: true,
        appBar:                 _buildAppBar(),
        body: Column(
          children: [
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: StoryBody(
                  story:            widget.story,
                  scrollController: _scrollController,
                  formattedDate:    _formattedDate,
                ),
              ),
            ),
            const AudioBar(),
          ],
        ),
      ),
    );
  }

  // ── AppBar with progress bar baked in ─────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Stack(
        children: [
          // Transparent app bar — back arrow only, no title
          AppBar(
            backgroundColor:           Colors.transparent,
            elevation:                 0,
            automaticallyImplyLeading: false,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: AppColors.bloodRed,
                size:  20,
              ),
              onPressed: _onBack,
            ),
          ),

          // ── Blood-red progress bar pinned to very top ──────────────
          Positioned(
            top:   0,
            left:  0,
            right: 0,
            child: SizedBox(
              height: 2,
              child: LinearProgressIndicator(
                value:           _readProgress,
                backgroundColor: const Color(0xFF1C1C1C),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.bloodRed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}