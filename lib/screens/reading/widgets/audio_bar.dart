import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/audio_provider.dart';

class AudioBar extends ConsumerWidget {
  const AudioBar({super.key});

  // ── Time formatter ──────────────────────────────────────────────────────
  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(audioServiceProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardSurface,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 0.5),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 12,
        top:    16,
        left:   20,
        right:  20,
      ),
      child: asyncState.when(
        // ── Provider initialising ─────────────────────────────────────
        loading: () => const _BarShell(child: _LoadingIndicator()),
        error:   (e, _) => _BarShell(
          child: Text(
            'Audio unavailable',
            style: GoogleFonts.inter(
                fontSize: 11, color: AppColors.mutedText),
          ),
        ),
        // ── Live state ────────────────────────────────────────────────
        data: (ui) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Progress row ────────────────────────────────────────
            Row(
              children: [
                Text(
                  _fmt(ui.position),
                  style: GoogleFonts.inter(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppColors.mutedText),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProgressBar(
                    progress:  ui.progress,
                    duration:  ui.duration,
                    onSeek:    (pos) => ref
                        .read(audioServiceProvider.notifier)
                        .seekTo(pos),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _fmt(ui.duration),
                  style: GoogleFonts.inter(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: AppColors.dimText),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Controls row ────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Skip back 15s
                _SkipButton(
                  icon:    Icons.replay_10_rounded,
                  onTap:   () => ref
                      .read(audioServiceProvider.notifier)
                      .skipBackward(),
                ),

                const SizedBox(width: 24),

                // Play / Pause / Buffer
                _PlayPauseButton(
                  isPlaying:   ui.isPlaying,
                  isBuffering: ui.isBuffering,
                  isLoaded:    ui.isLoaded,
                  onTap:       () => ref
                      .read(audioServiceProvider.notifier)
                      .togglePlayPause(),
                ),

                const SizedBox(width: 24),

                // Skip forward 15s
                _SkipButton(
                  icon:    Icons.forward_10_rounded,
                  onTap:   () => ref
                      .read(audioServiceProvider.notifier)
                      .skipForward(),
                ),
              ],
            ),

            // ── Error banner ─────────────────────────────────────────
            if (ui.errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                ui.errorMessage!,
                style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppColors.bloodRed,
                    letterSpacing: 1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

/// Shell used while the provider is loading or errored
class _BarShell extends StatelessWidget {
  final Widget child;
  const _BarShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Center(child: child),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 14, height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: AppColors.bloodRed,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'LOADING AUDIO',
          style: GoogleFonts.inter(
              fontSize: 9, letterSpacing: 2.5, color: AppColors.mutedText),
        ),
      ],
    );
  }
}

// ── Progress bar ─────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final double   progress;  // 0.0 – 1.0
  final Duration duration;
  final void Function(Duration) onSeek;

  const _ProgressBar({
    required this.progress,
    required this.duration,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) => _seekFromLocal(context, details.localPosition.dx),
      onHorizontalDragUpdate: (details) =>
          _seekFromLocal(context, details.localPosition.dx),
      child: SizedBox(
        height: 28, // generous hit area
        child: Align(
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Track
              Container(
                height: 2,
                decoration: BoxDecoration(
                  color:        AppColors.ashGrey,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              // Filled
              FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color:        AppColors.bloodRed,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
              // Thumb
              FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width:  10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.bloodRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _seekFromLocal(BuildContext context, double localX) {
    final box   = context.findRenderObject() as RenderBox;
    final ratio = (localX / box.size.width).clamp(0.0, 1.0);
    final target = Duration(
      milliseconds: (duration.inMilliseconds * ratio).round(),
    );
    onSeek(target);
  }
}

// ── Play / Pause button ───────────────────────────────────────────────────────

class _PlayPauseButton extends StatelessWidget {
  final bool       isPlaying;
  final bool       isBuffering;
  final bool       isLoaded;
  final VoidCallback onTap;

  const _PlayPauseButton({
    required this.isPlaying,
    required this.isBuffering,
    required this.isLoaded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoaded ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width:  58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isLoaded ? AppColors.bloodRed : AppColors.ashGrey,
          border: Border.all(
            color: isLoaded ? AppColors.bloodRed : AppColors.cardBorder,
            width: 0.5,
          ),
        ),
        child: isBuffering
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppColors.offWhite,
                ),
              )
            : Icon(
                isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: AppColors.offWhite,
                size:  28,
              ),
      ),
    );
  }
}

// ── Skip button ───────────────────────────────────────────────────────────────

class _SkipButton extends StatelessWidget {
  final IconData     icon;
  final VoidCallback onTap;

  const _SkipButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: AppColors.mutedText, size: 30),
    );
  }
}
