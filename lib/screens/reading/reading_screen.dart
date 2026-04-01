import 'package:flutter/foundation.dart' show kIsWeb;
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

  double _readProgress = 0.0;
  bool _isNavigatingOut = false; 

  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;
  late final dynamic _audioNotifier;

  @override
  void initState() {
    super.initState();
    _audioNotifier = ref.read(audioServiceProvider.notifier);

    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audioNotifier.loadStory(
        widget.story.audioUrl,
        title:    widget.story.title,
        author:   widget.story.author,
        imageUrl: 'https://images.unsplash.com/photo-1505635552518-3448ff116af3?q=80&w=1000&auto=format&fit=crop',
        storyId:  widget.story.id,
      );
    });
  }

  void _onScroll() {
    if (!mounted || _isNavigatingOut) return;

    final pos     = _scrollController.position;
    final max     = pos.maxScrollExtent;
    final current = pos.pixels;
    if (max <= 0) return;
    
    setState(() {
      _readProgress = (current / max).clamp(0.0, 1.0);
    });
  }

  // The ultimate fix for Flutter Web Audio Freezes
  void _safeExit() {
    if (_isNavigatingOut) return;
    _isNavigatingOut = true; // Lock down to prevent double-taps

    // 1. Get the user out of the screen IMMEDIATELY. No waiting.
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    // 2. Fire the audio pause into the background slightly later.
    // This allows the browser to clear the UI thread before handling audio.
    Future.delayed(const Duration(milliseconds: 50), () {
      try {
        _audioNotifier.pause(); // DO NOT use stop() on web here
      } catch (e) {
        debugPrint("Silent background pause handled: $e");
      }
    });
  }

  @override
  void dispose() {
    // Only standard UI cleanup here. No audio logic.
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }

    _fadeCtrl.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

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
      canPop: false, // We intercept the back gesture entirely
      onPopInvoked: (didPop) {
        if (didPop) return;
        _safeExit(); // Route back gestures to our safe exit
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

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Stack(
        children: [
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
              onPressed: _safeExit, // Route the back button to our safe exit
            ),
          ),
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