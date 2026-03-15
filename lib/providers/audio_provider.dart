import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';

// ── Service provider ─────────────────────────────────────────────────────────
// keepAlive: false — disposes automatically when ReadingScreen leaves the tree.

final audioServiceProvider =
    AsyncNotifierProvider.autoDispose<AudioNotifier, AudioUiState>(
  AudioNotifier.new,
);

// ── UI state snapshot ────────────────────────────────────────────────────────

class AudioUiState {
  final bool     isPlaying;
  final bool     isBuffering;
  final bool     isLoaded;
  final Duration position;
  final Duration duration;
  final String?  errorMessage;

  const AudioUiState({
    this.isPlaying    = false,
    this.isBuffering  = false,
    this.isLoaded     = false,
    this.position     = Duration.zero,
    this.duration     = Duration.zero,
    this.errorMessage,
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
  }) =>
      AudioUiState(
        isPlaying:    isPlaying    ?? this.isPlaying,
        isBuffering:  isBuffering  ?? this.isBuffering,
        isLoaded:     isLoaded     ?? this.isLoaded,
        position:     position     ?? this.position,
        duration:     duration     ?? this.duration,
        errorMessage: errorMessage,           // null clears the error
      );
}

// ── Notifier ─────────────────────────────────────────────────────────────────

class AudioNotifier extends AutoDisposeAsyncNotifier<AudioUiState> {
  late final NightmareAudioService _service;

  @override
  Future<AudioUiState> build() async {
    _service = NightmareAudioService();
    await _service.init();

    // ── Dispose when the provider leaves scope ───────────────────────────
    ref.onDispose(() => _service.dispose());

    // ── Wire streams → state ─────────────────────────────────────────────
    _service.playerStateStream.listen(_onPlayerState);
    _service.positionStream.listen(_onPosition);
    _service.durationStream.listen(_onDuration);

    return const AudioUiState();
  }

  // ── Stream handlers ──────────────────────────────────────────────────────

  void _onPlayerState(PlayerState ps) {
    final current = state.valueOrNull ?? const AudioUiState();
    final isBuffering =
        ps.processingState == ProcessingState.buffering ||
        ps.processingState == ProcessingState.loading;
    final isLoaded =
        ps.processingState != ProcessingState.idle &&
        ps.processingState != ProcessingState.loading;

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

  // ── Public API (called from UI) ──────────────────────────────────────────

  /// Load a story's audio URL. Called from ReadingScreen on mount.
  Future<void> loadStory(String audioUrl) async {
    if (audioUrl.isEmpty) return;
    try {
      state = AsyncValue.data(
        (state.valueOrNull ?? const AudioUiState()).copyWith(
          isBuffering: true,
          isLoaded:    false,
        ),
      );
      await _service.load(audioUrl);
    } catch (e) {
      state = AsyncValue.data(
        (state.valueOrNull ?? const AudioUiState()).copyWith(
          errorMessage: 'Could not load audio.',
        ),
      );
    }
  }

  Future<void> togglePlayPause() => _service.togglePlayPause();

  Future<void> seekTo(Duration position) => _service.seekTo(position);

  Future<void> skipForward()  => _service.seekRelative(const Duration(seconds: 15));
  Future<void> skipBackward() => _service.seekRelative(const Duration(seconds: -15));

  Future<void> stop() => _service.stop();
}