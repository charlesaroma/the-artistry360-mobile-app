// ─── Player Overlays ──────────────────────────────────────────────
// The smaller layers over the video. Each is plain: the screen decides
// when to show them.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/glass_panel.dart';
import 'package:artistry360_stream/ui/core/ui/rate_buttons.dart';

// ── Rating notice ──

/// "13+ · Contains language" at the start, like a broadcaster's notice.
class RatingNotice extends StatelessWidget {
  const RatingNotice(this.film, {super.key});
  final Film film;

  @override
  Widget build(BuildContext context) {
    final meaning = ratingMeaning(film.ageRating);
    if (meaning == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.only(left: AppSpace.md),
        decoration: const BoxDecoration(border: Border(left: BorderSide(color: AppColors.brand, width: 3))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AgeBadge(film.ageRating, large: true),
          const SizedBox(width: AppSpace.md),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(meaning.$1, style: AppText.bodyStrong),
            Text(film.advisories.isEmpty ? 'No content warnings' : advisoryLine(film.advisories), style: AppText.small),
          ]),
        ]),
      ),
    );
  }
}

// ── Up next ──

/// The next episode, with a countdown ring; it plays when the ring closes.
class UpNextCard extends StatelessWidget {
  const UpNextCard({super.key, required this.episode, required this.secondsLeft, required this.total, required this.onPlay, required this.onCancel});
  final Episode episode;
  final int secondsLeft;
  final int total;
  final VoidCallback onPlay;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Up next: ${episode.label}, ${episode.title}, in $secondsLeft seconds',
      child: GlassPanel(
        radius: AppRadii.card,
        padding: const EdgeInsets.all(AppSpace.lg),
        child: SizedBox(
          width: 300,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              SizedBox.square(
                dimension: 36,
                child: Stack(alignment: Alignment.center, children: [
                  CircularProgressIndicator(value: 1 - secondsLeft / total, strokeWidth: 3, color: AppColors.brand, backgroundColor: Colors.white24),
                  Text('$secondsLeft', style: AppText.caption.copyWith(color: AppColors.textPrimary)),
                ]),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('UP NEXT · ${episode.label}', style: AppText.eyebrow),
                  Text(episode.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong),
                ]),
              ),
            ]),
            const SizedBox(height: AppSpace.md),
            Row(children: [
              Expanded(child: AppButton.light(label: 'Play now', icon: Icons.play_arrow_rounded, expand: true, onPressed: onPlay)),
              const SizedBox(width: AppSpace.sm),
              AppButton.glass(label: 'Cancel', onPressed: onCancel),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ── The end ──

/// When a film (or the last episode out) ends: rate it, watch again, or go.
class EndScreen extends StatelessWidget {
  const EndScreen({super.key, required this.film, required this.onReplay, required this.onClose, this.onNext});
  final Film film;
  final VoidCallback onReplay;
  final VoidCallback onClose;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.82),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(film.title, textAlign: TextAlign.center, style: AppText.title),
              const SizedBox(height: AppSpace.sm),
              Text('How was it?', style: AppText.lead),
              const SizedBox(height: AppSpace.lg),
              RateButtons(titleId: film.id),
              const SizedBox(height: AppSpace.xl),
              Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, alignment: WrapAlignment.center, children: [
                if (onNext != null) AppButton.light(label: 'Next episode', icon: Icons.skip_next_rounded, onPressed: onNext),
                AppButton.glass(label: 'Watch again', icon: Icons.replay_rounded, onPressed: onReplay),
                AppButton.glass(label: 'Back to title', icon: Icons.arrow_back_rounded, onPressed: onClose),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Double-tap seek ──

/// The "−10" / "+10" that flashes on the side double-tapped.
class SeekFlash extends StatelessWidget {
  const SeekFlash({super.key, required this.forward});
  final bool forward;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: forward ? const Alignment(0.6, 0) : const Alignment(-0.6, 0),
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(forward ? Icons.fast_forward_rounded : Icons.fast_rewind_rounded, size: 30),
          Text(forward ? '+10 s' : '−10 s', style: AppText.caption.copyWith(color: AppColors.textPrimary)),
        ]),
      ),
    );
  }
}

// ── Screen recording (iOS) ──

/// iOS can't block recording, so the picture is covered while it runs.
class CapturedCover extends StatelessWidget {
  const CapturedCover({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.section),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.videocam_off_outlined, size: 44, color: AppColors.textMuted),
            const SizedBox(height: AppSpace.md),
            Text('The video is hidden while your screen is being recorded or mirrored.', textAlign: TextAlign.center, style: AppText.body),
          ]),
        ),
      ),
    );
  }
}

// ── Wi-Fi only ──

/// "Wi-Fi only" is on and the phone is on mobile data: ask before streaming.
class MobileDataPrompt extends StatelessWidget {
  const MobileDataPrompt({super.key, required this.onPlayAnyway, required this.onClose});
  final VoidCallback onPlayAnyway;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.section),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.signal_cellular_alt_rounded, size: 44, color: AppColors.brand),
          const SizedBox(height: AppSpace.md),
          Text("You're on mobile data", style: AppText.subheading),
          const SizedBox(height: AppSpace.sm),
          Text('Wi-Fi only is on in your playback settings. Streaming uses your data bundle.', textAlign: TextAlign.center, style: AppText.small),
          const SizedBox(height: AppSpace.xl),
          Wrap(spacing: AppSpace.sm, children: [
            AppButton(label: 'Play anyway', onPressed: onPlayAnyway),
            AppButton.glass(label: 'Not now', onPressed: onClose),
          ]),
        ]),
      ),
    );
  }
}
