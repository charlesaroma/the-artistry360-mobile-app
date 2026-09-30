// ─── Player Settings Sheet ────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_chip.dart';
import 'package:artistry360_stream/ui/core/view_models/playback_settings_viewmodel.dart';

/// Speed, subtitles (track and size), and the auto switches. The same
/// switches live in Account › Playback; changing them here changes them there.
class PlayerSettingsSheet extends ConsumerWidget {
  const PlayerSettingsSheet({super.key, required this.speed, required this.onSpeed, required this.captions, required this.caption, required this.onCaption});

  final double speed;
  final ValueChanged<double> onSpeed;
  final List<Caption> captions;

  /// The track showing, or null for off.
  final Caption? caption;
  final ValueChanged<Caption?> onCaption;

  static const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(playbackSettingsProvider).value ?? const PlaybackPrefs();
    final settings = ref.read(playbackSettingsProvider.notifier);

    Widget label(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.lg, AppSpace.xl, AppSpace.sm),
          child: Text(text.toUpperCase(), style: AppText.caption.copyWith(letterSpacing: 1.6, fontWeight: FontWeight.w700)),
        );
    Widget chips(List<Widget> children) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          child: Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, children: children),
        );

    return ListView(shrinkWrap: true, children: [
      // ── Speed ──
      label('Speed'),
      chips([
        for (final s in speeds)
          AppChip(label: s == 1 ? 'Normal' : '${s}x', selected: s == speed, onTap: () => onSpeed(s)),
      ]),
      // ── Subtitles ──
      label('Subtitles'),
      chips([
        AppChip(label: 'Off', selected: caption == null, onTap: () => onCaption(null)),
        for (final c in captions) AppChip(label: c.label, selected: caption?.src == c.src, onTap: () => onCaption(c)),
      ]),
      if (captions.isNotEmpty) ...[
        label('Subtitle size'),
        chips([
          for (final size in CaptionSize.values)
            AppChip(
              label: '${size.name[0].toUpperCase()}${size.name.substring(1)}',
              selected: prefs.captionSize == size,
              onTap: () => settings.set((p) => p.copyWith(captionSize: size)),
            ),
        ]),
      ],
      // ── Auto ──
      const SizedBox(height: AppSpace.md),
      SwitchListTile(
        value: prefs.autoNext,
        onChanged: (v) => settings.set((p) => p.copyWith(autoNext: v)),
        title: Text('Auto next', style: AppText.body),
        subtitle: Text('The next episode starts after a short countdown.', style: AppText.caption),
      ),
      SwitchListTile(
        value: prefs.autoSkip,
        onChanged: (v) => settings.set((p) => p.copyWith(autoSkip: v)),
        title: Text('Auto skip intro', style: AppText.body),
        subtitle: Text('Series jump past the opening titles.', style: AppText.caption),
      ),
    ]);
  }
}
