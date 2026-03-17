import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

class NightmareAudioService {
  late final AudioPlayer _player;
  AudioSource? _currentSource;

  NightmareAudioService() {
    _player = AudioPlayer();
  }

  // ── Exposed streams ───────────────────────────────────────────────────────
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration?>   get durationStream    => _player.durationStream;
  Stream<Duration>    get positionStream    => _player.positionStream;
  Stream<double>      get bufferedStream    =>
      _player.bufferedPositionStream.map((buffered) {
        final total = _player.duration?.inMilliseconds ?? 1;
        return buffered.inMilliseconds / total;
      });

  bool            get isPlaying       => _player.playing;
  Duration        get position        => _player.position;
  Duration        get duration        => _player.duration ?? Duration.zero;
  ProcessingState get processingState => _player.processingState;

  // ── Tells the provider whether the in-memory source is still alive ────────
  bool get hasSource => _currentSource != null;

  // ── Session setup ─────────────────────────────────────────────────────────

  Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions:
          AVAudioSessionCategoryOptions.allowBluetooth,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      avAudioSessionRouteSharingPolicy:
          AVAudioSessionRouteSharingPolicy.defaultPolicy,
      avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.music,
        flags:       AndroidAudioFlags.none,
        usage:       AndroidAudioUsage.media,
      ),
      androidAudioFocusGainType:  AndroidAudioFocusGainType.gain,
      androidWillPauseWhenDucked: true,
    ));

    // Pause on interruption — never auto-resume
    session.interruptionEventStream.listen((event) {
      if (event.begin) _player.pause();
      // No else — user taps play intentionally every time
    });

    // Pause on headphone unplug
    session.becomingNoisyEventStream.listen((_) => _player.pause());
  }

  // ── Load ──────────────────────────────────────────────────────────────────

  Future<void> load(
    String url, {
    required String title,
    required String author,
    required String imageUrl,
  }) async {
    try {
      final source = AudioSource.uri(
        Uri.parse(url),
        tag: MediaItem(
          id:       url,
          title:    title,
          artist:   author,
          album:    'Nightmare Daily',
          artUri:   Uri.parse(imageUrl),
          duration: null,
        ),
      );

      _currentSource = source;
      await _player.setAudioSource(source, preload: true);
    } catch (e) {
      rethrow;
    }
  }

  // ── Reload from cached source ─────────────────────────────────────────────
  // Primary recovery path after OS kills the background service.
  // Uses the AudioSource already in memory — no network metadata needed.

  Future<void> reloadFromCache() async {
    if (_currentSource == null) return;
    try {
      await _player.setAudioSource(_currentSource!, preload: true);
    } catch (e) {
      rethrow;
    }
  }

  // ── Playback controls ─────────────────────────────────────────────────────

  Future<void> play() async {
    // Guard: if OS cleared the player, reload before playing
    if (_player.processingState == ProcessingState.idle &&
        _currentSource != null) {
      await _player.setAudioSource(_currentSource!, preload: true);
    } else if (_player.processingState == ProcessingState.completed) {
      // Story finished naturally — rewind to start
      await _player.seek(Duration.zero);
    }
    await _player.play();
  }

  Future<void> pause() => _player.pause();

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Player may already be idle if OS killed the background service
    }
  }

  Future<void> togglePlayPause() async {
    _player.playing ? await _player.pause() : await play();
  }

  Future<void> seekTo(Duration position) => _player.seek(position);

  Future<void> seekRelative(Duration offset) {
    final target  = _player.position + offset;
    final clamped = target.isNegative
        ? Duration.zero
        : (target > duration ? duration : target);
    return _player.seek(clamped);
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  Future<void> dispose() async {
    try {
      await _player.stop();
      await _player.dispose();
    } catch (_) {
      // Swallow disposal errors — provider is already leaving scope
    }
  }
}