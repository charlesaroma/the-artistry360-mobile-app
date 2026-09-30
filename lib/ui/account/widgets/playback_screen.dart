// ─── Playback Screen ──────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/playback_prefs.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_chip.dart';
import 'package:artistry360_stream/ui/core/view_models/playback_settings_viewmodel.dart';

/// Player settings for this phone; the same switches sit under the player.
class PlaybackScreen extends ConsumerWidget {
  const PlaybackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(playbackSettingsProvider).value ?? const PlaybackPrefs();
    final set = ref.read(playbackSettingsProvider.notifier).set;
    SwitchListTile row(String title, String hint, bool value, PlaybackPrefs Function(bool) change) => SwitchListTile(
          value: value,
          onChanged: (v) => set((_) => change(v)),
          title: Text(title, style: AppText.bodyStrong.copyWith(fontSize: 15)),
          subtitle: Text(hint, style: AppText.small.copyWith(fontSize: 13)),
        );

    return AccountPage(title: 'Playback', intro: 'These apply on this phone.', children: [
      AccountGroup(title: 'Watching', children: [
        row('Auto next', 'The next episode starts after a short countdown.', p.autoNext, (v) => p.copyWith(autoNext: v)),
        row('Auto skip intro', 'Series jump past the opening titles.', p.autoSkip, (v) => p.copyWith(autoSkip: v)),
      ]),
      AccountGroup(title: 'Subtitles', children: [
        row('Subtitles on', 'Start every title with subtitles, where there are some.', p.subtitles, (v) => p.copyWith(subtitles: v)),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.lg),
          child: Wrap(spacing: AppSpace.sm, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('Size', style: AppText.small),
            for (final size in CaptionSize.values)
              AppChip(label: '${size.name[0].toUpperCase()}${size.name.substring(1)}', selected: p.captionSize == size, onTap: () => set((x) => x.copyWith(captionSize: size))),
          ]),
        ),
      ]),
      AccountGroup(title: 'Data', children: [
        row('Wi-Fi only', 'Ask before streaming on mobile data.', p.wifiOnly, (v) => p.copyWith(wifiOnly: v)),
        row('Data saver', 'Up to 480p: about a third of the data of HD.', p.dataSaver, (v) => p.copyWith(dataSaver: v)),
      ]),
    ]);
  }
}
