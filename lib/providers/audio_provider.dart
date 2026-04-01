import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../data/local/progress_repository.dart';
import '../services/audio_service.dart';

// ── Repository provider ───────────────────────────────────────────────────────

final progressRepositoryProvider = Provider<ProgressRepository>(
  (_) => ProgressRepository(),
);

// ── Main audio provider ───────────────────────────────────────────────────────

final audioServiceProvider =
    AsyncNotifierProvider<AudioNotifier, AudioUiState>(
  AudioNotifier.new,
);

// ── UI state snapshot ─────────────────────────────────────────────────────────

class AudioUiState {
  final bool     isPlaying;
  final bool     isBuffering;
  final bool     isLoaded;
  final Duration position;
  final Duration duration;
  final String?  errorMessage;
  final bool     resumedFromSave;   // true = we seeked to a saved position

  const AudioUiState({
    this.isPlaying       = false,
    this.isBuffering     = false,
    this.isLoaded        = false,
    this.position        = Duration.zero,
    this.duration        = Duration.zero,
    this.errorMessage,
    this.resumedFromSave = false,
  });

  double get progress {
    if (duration.inMilliseconds == 0) return 0.0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  AudioUiState copyWith({
    bool?     isPlaying,
    bool?     isBuffering,
    bool?     isLoaded,
    Duration? position,
    Duration? duration,
    String?   errorMessage,
    bool?     resumedFromSave,
  }) =>
      AudioUiState(
        isPlaying:       isPlaying       ?? this.isPlaying,
        isBuffering:     isBuffering     ?? this.isBuffering,
        isLoaded:        isLoaded        ?? this.isLoaded,
        position:        position        ?? this.position,
        duration:        duration        ?? this.duration,
        errorMessage:    errorMessage,
        resumedFromSave: resumedFromSave ?? this.resumedFromSave,
      );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class AudioNotifier extends AsyncNotifier<AudioUiState> {
  late final NightmareAudioService _service;
  late final ProgressRepository    _progress;

  // Cached story details for OS-kill recovery
  String? _lastAudioUrl;
  String? _lastTitle;
  String? _lastAuthor;
  String? _lastImageUrl;
  String? _lastStoryId;

  bool    _isReloading   = false;

  // Periodic save timer — saves position every 5 seconds while playing
  Timer?  _saveTimer;

  // Save-on-pause debounce — saves immediately when user pauses
  static const _saveInterval = Duration(seconds: 5);

  // Completion threshold — clear saved progress when within last 30s
  static const _completionThreshold = Duration(seconds: 30);

  @override
  Future<AudioUiState> build() async {
    _service  = NightmareAudioService();
    _progress = ref.read(progressRepositoryProvider);

    await _service.init();

    ref.onDispose(() {
      _saveTimer?.cancel();
      _service.dispose();
    });

    _service.playerStateStream.listen(_onPlayerState);
    _service.positionStream.listen(_onPosition);
    _service.durationStream.listen(_onDuration);

    return const AudioUiState();
  }

  // ── Stream handlers ───────────────────────────────────────────────────────

  void _onPlayerState(PlayerState ps) {
    final current = state.valueOrNull ?? const AudioUiState();

    // ── OS background service kill detection ──────────────────────────────
    if (ps.processingState == ProcessingState.idle &&
        !ps.playing         &&
        _lastAudioUrl != null &&
        !_isReloading) {
      _reloadSilently();
      return;
    }

    // ── Save position immediately on pause ────────────────────────────────
    if (!ps.playing && current.isPlaying) {
      _persistCurrentPosition();
    }

    // ── Start / stop periodic save timer based on play state ─────────────
    if (ps.playing) {
      _startSaveTimer();
    } else {
      _stopSaveTimer();
    }

    // ── Clear saved progress when story completes ─────────────────────────
    if (ps.processingState == ProcessingState.completed) {
      _clearSavedPosition();
    }

    final isBuffering =
        ps.processingState == ProcessingState.buffering ||
        ps.processingState == ProcessingState.loading;

    final isLoaded = ps.processingState != ProcessingState.idle;

    state = AsyncValue.data(current.copyWith(
      isPlaying:   ps.playing,
      isBuffering: isBuffering,
      isLoaded:    isLoaded,
    ));
  }

  void _onPosition(Duration position) {
    final current = state.valueOrNull ?? const AudioUiState();
    state = AsyncValue.data(current.copyWith(position: position));
  }

  void _onDuration(Duration? duration) {
    if (duration == null) return;
    final current = state.valueOrNull ?? const AudioUiState();
    state = AsyncValue.data(current.copyWith(duration: duration));
  }

  // ── Progress persistence helpers ──────────────────────────────────────────

  void _startSaveTimer() {
    _saveTimer?.cancel();
    _saveTimer = Timer.periodic(_saveInterval, (_) {
      _persistCurrentPosition();
    });
  }

  void _stopSaveTimer() {
    _saveTimer?.cancel();
    _saveTimer = null;
  }

  Future<void> _persistCurrentPosition() async {
    final storyId  = _lastStoryId;
    final position = _service.position;
    final duration = _service.duration;
    if (storyId == null || position.inMilliseconds <= 0) return;

    // If within the last 30 seconds, treat as complete and clear progress
    // so the next session starts from the beginning instead of near the end
    if (duration.inSeconds > 0 &&
        (duration - position) <= _completionThreshold) {
      await _progress.clearPosition(storyId);
      return;
    }

    await _progress.savePosition(storyId, position);
  }

  Future<void> _clearSavedPosition() async {
    if (_lastStoryId != null) {
      await _progress.clearPosition(_lastStoryId!);
    }
  }

  // ── Resume from saved position ────────────────────────────────────────────
  // Called after the audio source is loaded and duration is known.
  // Seeks silently — does NOT play.

  Future<void> _resumeIfSaved() async {
    final storyId = _lastStoryId;
    if (storyId == null) return;

    final saved = _progress.loadPosition(storyId);
    if (saved <= Duration.zero) return;

    await _service.seekTo(saved);

    state = AsyncValue.data(
      (state.valueOrNull ?? const AudioUiState()).copyWith(
        position:        saved,
        resumedFromSave: true,
      ),
    );
  }

  // ── Silent reload after OS service kill ───────────────────────────────────

  Future<void> _reloadSilently() async {
    if (_isReloading) return;
    _isReloading = true;

    state = AsyncValue.data(
      (state.valueOrNull ?? const AudioUiState()).copyWith(
        isPlaying:   false,
        isBuffering: true,
        isLoaded:    false,
        position:    Duration.zero,
      ),
    );

    try {
      if (_service.hasSource) {
        await _service.reloadFromCache();
      } else if (_lastAudioUrl != null) {
        await _service.load(
          _lastAudioUrl!,
          title:    _lastTitle    ?? 'Nightmare Daily',
          author:   _lastAuthor   ?? 'Anonymous',
          imageUrl: _lastImageUrl ?? '',
        );
      }
      // After reload, restore the saved position so scrubber is correct
      await _resumeIfSaved();
    } catch (e) {
      state = AsyncValue.data(
        (state.valueOrNull ?? const AudioUiState()).copyWith(
          isBuffering:  false,
          isLoaded:     false,
          errorMessage: 'Tap play to reload.',
        ),
      );
    } finally {
      _isReloading = false;
    }
  }

  // ── Public API ────────────────────────────────────────────────────────────

  Future<void> loadStory(
    String audioUrl, {
    required String title,
    required String author,
    required String imageUrl,
    required String storyId,           // ← needed to key the saved position
  }) async {
    if (audioUrl.isEmpty) return;

    _lastAudioUrl  = audioUrl;
    _lastTitle     = title;
    _lastAuthor    = author;
    _lastImageUrl  = imageUrl;
    _lastStoryId   = storyId;

    try {
      state = AsyncValue.data(
        (state.valueOrNull ?? const AudioUiState()).copyWith(
          isBuffering: true,
          isLoaded:    false,
        ),
      );

      await _service.load(
        audioUrl,
        title:    title,
        author:   author,
        imageUrl: imageUrl,
      );

      // Seek to saved position after load — silent, no auto-play
      await _resumeIfSaved();

    } catch (e) {
      state = AsyncValue.data(
        (state.valueOrNull ?? const AudioUiState()).copyWith(
          errorMessage: 'Could not load audio.',
        ),
      );
    }
  }

  Future<void> togglePlayPause() => _service.togglePlayPause();

  Future<void> pause() async {
    // If it's playing, we toggle it to pause. 
    if (state.valueOrNull?.isPlaying == true) {
      await _service.togglePlayPause();
    }
    await _persistCurrentPosition();
    _stopSaveTimer();
  }

  Future<void> seekTo(Duration position) async {
    await _service.seekTo(position);
    // Save immediately after manual seek
    _persistCurrentPosition();
  }

  Future<void> skipForward() async {
    await _service.seekRelative(const Duration(seconds: 15));
    _persistCurrentPosition();
  }

  Future<void> skipBackward() async {
    await _service.seekRelative(const Duration(seconds: -15));
    _persistCurrentPosition();
  }

  Future<void> stop() async {
    await _persistCurrentPosition();   // save before stopping
    await _service.stop();
    _stopSaveTimer();
  }
}