// ─── Player Layers ────────────────────────────────────────────────
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart' hide Caption;

import 'package:artistry360_stream/domain/models/playback_prefs.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/player/view_models/playback_session.dart';
import 'package:artistry360_stream/ui/player/widgets/player_controls.dart';
import 'package:artistry360_stream/ui/player/widgets/player_overlays.dart';

/// The player's stack, bottom to top: video and subtitles, loading and
/// problems, flashes and the rating notice, controls, Up next or the end,
/// the recording cover, and always a way out. Plain values in, no logic.
class PlayerLayers extends StatelessWidget {
  const PlayerLayers({
    super.key,
    required this.session,
    required this.captionSize,
    required this.controls,
    required this.notice,
    required this.captured,
    required this.flash,
    required this.onTap,
    required this.onDoubleTapDown,
    required this.onDoubleTap,
    required this.onClose,
    required this.onSettings,
    required this.onSeekBy,
    required this.onTogglePlay,
    required this.onScrubStart,
    required this.onScrubEnd,
    required this.onRetry,
    required this.onPlayAnyway,
    required this.onReplay,
  });

  final PlaybackSession session;
  final CaptionSize captionSize;
  final bool controls, notice, captured;
  final bool? flash;
  final VoidCallback onTap, onDoubleTap, onClose, onSettings, onTogglePlay, onScrubStart, onRetry, onPlayAnyway, onReplay;
  final GestureTapDownCallback onDoubleTapDown;
  final ValueChanged<int> onSeekBy;
  final ValueChanged<Duration> onScrubEnd;

  @override
  Widget build(BuildContext context) {
    final s = session, video = s.video, film = s.film;
    final ready = video != null && film != null;
    return Stack(fit: StackFit.expand, children: [
      if (ready) _Picture(video: video, captionOn: s.caption != null, captionSize: captionSize, lifted: controls, onTap: onTap, onDoubleTapDown: onDoubleTapDown, onDoubleTap: onDoubleTap),
      // ── Waiting and problems ──
      if (video != null) _Buffering(video: video, ended: s.ended),
      if (video == null && s.error == null && !s.needsWifiOk) const Center(child: OrbitMark(height: 64, motion: OrbitMotion.spin)),
      if (s.sting) const ColoredBox(color: Colors.black, child: Center(child: OrbitMark(height: 88, motion: OrbitMotion.press))),
      if (s.error != null) SafeArea(child: ErrorView(error: s.error!, onRetry: onRetry)),
      // Development builds only: what actually went wrong, to report it.
      if (kDebugMode && s.errorDetail != null)
        Positioned(
          left: AppSpace.xl,
          right: AppSpace.xl,
          bottom: AppSpace.lg,
          child: SafeArea(child: SelectableText(s.errorDetail!, maxLines: 4, style: const TextStyle(fontSize: 11, color: Colors.white54, fontFamily: 'Menlo'))),
        ),
      if (s.needsWifiOk) MobileDataPrompt(onPlayAnyway: onPlayAnyway, onClose: onClose),
      // ── Flashes and the notice ──
      if (flash != null) IgnorePointer(child: SeekFlash(forward: flash!)),
      if (film != null)
        Positioned(
          left: AppSpace.huge,
          top: AppSpace.xxl,
          child: IgnorePointer(child: AnimatedOpacity(opacity: notice && !controls ? 1 : 0, duration: AppDurations.slow, child: RatingNotice(film))),
        ),
      // ── Controls ──
      if (ready)
        IgnorePointer(
          ignoring: !controls || s.ended,
          child: AnimatedOpacity(
            opacity: controls && !s.ended ? 1 : 0,
            duration: AppDurations.base,
            child: ValueListenableBuilder(
              valueListenable: video,
              builder: (_, v, _) => PlayerControls(
                video: video,
                title: film.title,
                subtitle: s.episode == null ? null : '${s.episode!.label} · ${s.episode!.title}',
                onClose: onClose,
                onSettings: onSettings,
                onSeekBy: onSeekBy,
                onTogglePlay: onTogglePlay,
                onScrubStart: onScrubStart,
                onScrubEnd: onScrubEnd,
                onSkipIntro: s.inIntro(v.position) ? s.skipIntro : null,
                onNextEpisode: s.next == null ? null : s.playNext,
              ),
            ),
          ),
        ),
      // ── Up next · the end ──
      if (s.countdown != null && s.next != null)
        Positioned(
          right: AppSpace.xxl,
          bottom: AppSpace.xxl,
          child: SafeArea(child: UpNextCard(episode: s.next!, secondsLeft: s.countdown!, total: PlaybackSession.upNextSeconds, onPlay: s.playNext, onCancel: s.cancelCountdown)),
        ),
      if (s.ended && s.countdown == null && film != null) EndScreen(film: film, onReplay: onReplay, onClose: onClose, onNext: s.next == null ? null : s.playNext),
      if (captured) const CapturedCover(),
      // Always a way out, even before the video exists.
      if (video == null || captured)
        Positioned(
          top: AppSpace.md,
          left: AppSpace.md,
          child: SafeArea(child: AppIconButton(icon: Icons.close_rounded, tooltip: 'Close player', onPressed: onClose)),
        ),
    ]);
  }
}

/// The video, its subtitles, and the tap and double-tap gestures.
class _Picture extends StatelessWidget {
  const _Picture({required this.video, required this.captionOn, required this.captionSize, required this.lifted, required this.onTap, required this.onDoubleTapDown, required this.onDoubleTap});
  final VideoPlayerController video;
  final bool captionOn;
  final CaptionSize captionSize;

  /// Controls are showing: subtitles sit above the scrub bar.
  final bool lifted;
  final VoidCallback onTap, onDoubleTap;
  final GestureTapDownCallback onDoubleTapDown;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onDoubleTapDown: onDoubleTapDown,
      onDoubleTap: onDoubleTap,
      child: Stack(fit: StackFit.expand, children: [
        Center(child: AspectRatio(aspectRatio: video.value.aspectRatio, child: VideoPlayer(video))),
        ValueListenableBuilder(
          valueListenable: video,
          builder: (_, v, _) => AnimatedPositioned(
            duration: AppDurations.base,
            left: AppSpace.huge,
            right: AppSpace.huge,
            bottom: lifted ? 110 : AppSpace.xxl,
            child: IgnorePointer(
              child: ClosedCaption(
                text: captionOn ? v.caption.text : null,
                textStyle: TextStyle(fontFamily: 'Quicksand', fontSize: captionSize.points, color: Colors.white, height: 1.35),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Buffering extends StatelessWidget {
  const _Buffering({required this.video, required this.ended});
  final VideoPlayerController video;
  final bool ended;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: video,
        builder: (_, v, _) => v.isBuffering && !ended ? const Center(child: IgnorePointer(child: OrbitMark(height: 56, motion: OrbitMotion.spin))) : const SizedBox.shrink(),
      );
}
