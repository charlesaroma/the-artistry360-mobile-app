// ─── Player Controls ──────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';

/// "1:02:03" or "4:05".
String clock(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// Everything drawn over the video while controls are showing: close, the
/// title, settings, ±10 s, play/pause, the scrub bar, and Skip intro or Next
/// episode when they apply. Rebuilds from the controller, not the screen.
class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.video,
    required this.title,
    required this.subtitle,
    required this.onClose,
    required this.onSettings,
    required this.onSeekBy,
    required this.onTogglePlay,
    required this.onScrubStart,
    required this.onScrubEnd,
    this.onSkipIntro,
    this.onNextEpisode,
  });

  final VideoPlayerController video;
  final String title;
  final String? subtitle;
  final VoidCallback onClose;
  final VoidCallback onSettings;
  final ValueChanged<int> onSeekBy;
  final VoidCallback onTogglePlay;
  final VoidCallback onScrubStart;
  final ValueChanged<Duration> onScrubEnd;

  /// Shown while the intro plays (and auto-skip is off).
  final VoidCallback? onSkipIntro;
  final VoidCallback? onNextEpisode;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // Dark at the edges so white controls read over any picture.
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xB3000000), Color(0x00000000), Color(0x00000000), Color(0xCC000000)],
          stops: [0, 0.3, 0.6, 1],
        ),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.all(AppSpace.md),
        child: Column(children: [
          // ── Top: close · title · settings ──
          Row(children: [
            AppIconButton(icon: Icons.close_rounded, tooltip: 'Close player', onPressed: onClose),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.subheading),
                if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.small),
              ]),
            ),
            AppIconButton(icon: Icons.tune_rounded, tooltip: 'Playback settings', onPressed: onSettings),
          ]),
          // ── Middle: back 10 · play/pause · forward 10 ──
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: video,
              builder: (_, v, _) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                AppIconButton(icon: Icons.replay_10_rounded, tooltip: 'Back 10 seconds', size: 56, onPressed: () => onSeekBy(-10)),
                const SizedBox(width: AppSpace.section),
                AppIconButton(
                  icon: v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  tooltip: v.isPlaying ? 'Pause' : 'Play',
                  size: 76,
                  onPressed: onTogglePlay,
                ),
                const SizedBox(width: AppSpace.section),
                AppIconButton(icon: Icons.forward_10_rounded, tooltip: 'Forward 10 seconds', size: 56, onPressed: () => onSeekBy(10)),
              ]),
            ),
          ),
          // ── Bottom: skip intro / next episode, then the scrub bar ──
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (onSkipIntro != null) AppButton.light(label: 'Skip intro', icon: Icons.fast_forward_rounded, onPressed: onSkipIntro),
            if (onNextEpisode != null) ...[
              const SizedBox(width: AppSpace.sm),
              AppButton.glass(label: 'Next episode', icon: Icons.skip_next_rounded, onPressed: onNextEpisode),
            ],
          ]),
          const SizedBox(height: AppSpace.sm),
          _Scrubber(video: video, onStart: onScrubStart, onEnd: onScrubEnd),
        ]),
      ),
    );
  }
}

/// Time played, a slider that seeks when let go (so dragging doesn't fetch
/// every frame on the way), buffered video shown behind, and time left.
class _Scrubber extends StatefulWidget {
  const _Scrubber({required this.video, required this.onStart, required this.onEnd});
  final VideoPlayerController video;
  final VoidCallback onStart;
  final ValueChanged<Duration> onEnd;

  @override
  State<_Scrubber> createState() => _ScrubberState();
}

class _ScrubberState extends State<_Scrubber> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.video,
      builder: (_, v, _) {
        final total = v.duration.inMilliseconds.toDouble();
        if (total <= 0) return const SizedBox(height: 48);
        final at = (_drag ?? v.position.inMilliseconds.toDouble()).clamp(0.0, total);
        final buffered = v.buffered.isEmpty ? 0.0 : v.buffered.last.end.inMilliseconds.toDouble().clamp(0.0, total);
        return Row(children: [
          SizedBox(width: 64, child: Text(clock(Duration(milliseconds: at.round())), style: AppText.caption.copyWith(color: AppColors.textPrimary, fontFeatures: const [FontFeature.tabularFigures()]))),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: AppColors.brand,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                secondaryActiveTrackColor: Colors.white.withValues(alpha: 0.45),
                thumbColor: AppColors.brand,
                overlayColor: AppColors.brand.withValues(alpha: 0.2),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: at,
                max: total,
                secondaryTrackValue: buffered,
                semanticFormatterCallback: (x) => clock(Duration(milliseconds: x.round())),
                onChangeStart: (x) {
                  widget.onStart();
                  setState(() => _drag = x);
                },
                onChanged: (x) => setState(() => _drag = x),
                onChangeEnd: (x) {
                  setState(() => _drag = null);
                  widget.onEnd(Duration(milliseconds: x.round()));
                },
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              '-${clock(Duration(milliseconds: (total - at).round()))}',
              textAlign: TextAlign.right,
              style: AppText.caption.copyWith(color: AppColors.textPrimary, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ]);
      },
    );
  }
}
