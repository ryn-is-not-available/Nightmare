import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Wraps just_audio with session configuration and clean lifecycle management.
/// One instance lives inside the Riverpod provider — never instantiated
/// directly from UI code.
class NightmareAudioService {
  final AudioPlayer _player = AudioPlayer();

  // ── Exposed streams (read-only) ──────────────────────────────────────────
  Stream<PlayerState>   get playerStateStream   => _player.playerStateStream;
  Stream<Duration?>     get durationStream       => _player.durationStream;
  Stream<Duration>      get positionStream       => _player.positionStream;
  Stream<double>        get bufferedStream       =>
      _player.bufferedPositionStream.map((buffered) {
        final total = _player.duration?.inMilliseconds ?? 1;
        return buffered.inMilliseconds / total;
      });

  bool     get isPlaying  => _player.playing;
  Duration get position   => _player.position;
  Duration get duration   => _player.duration ?? Duration.zero;

  // ── Session setup ────────────────────────────────────────────────────────

  /// Call once when the provider is created.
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
      androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      androidWillPauseWhenDucked: true,
    ));

    // Pause on audio-focus loss (phone call, other app, etc.)
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        _player.pause();
      } else {
        if (event.type == AudioInterruptionType.pause) {
          _player.play();
        }
      }
    });

    session.becomingNoisyEventStream.listen((_) => _player.pause());
  }

  // ── Playback controls ────────────────────────────────────────────────────

  /// Load a new URL and immediately prepare the buffer.
  /// Does NOT auto-play — caller decides when to play.
  Future<void> load(String url) async {
    try {
      await _player.setAudioSource(
        AudioSource.uri(Uri.parse(url)),
        preload: true,
      );
    } catch (e) {
      // Surface the error to the provider via the playerStateStream error path
      rethrow;
    }
  }

  Future<void> play()   => _player.play();
  Future<void> pause()  => _player.pause();
  Future<void> stop()   => _player.stop();

  Future<void> togglePlayPause() async {
    _player.playing ? await _player.pause() : await _player.play();
  }

  /// Seek to an absolute position.
  Future<void> seekTo(Duration position) => _player.seek(position);

  /// Seek by a relative offset — used for skip-forward / skip-back buttons.
  Future<void> seekRelative(Duration offset) {
    final target = _player.position + offset;
    final clamped = target.isNegative
        ? Duration.zero
        : (target > duration ? duration : target);
    return _player.seek(clamped);
  }

  // ── Lifecycle ────────────────────────────────────────────────────────────

  Future<void> dispose() async {
    await _player.stop();
    await _player.dispose();
  }
}