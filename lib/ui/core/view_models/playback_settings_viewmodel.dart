// ─── Playback Settings View Model ─────────────────────────────────
// Shared by the player and the Account tab.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

part 'playback_settings_viewmodel.g.dart';

/// Player settings on this device.
@Riverpod(keepAlive: true)
class PlaybackSettings extends _$PlaybackSettings {
  @override
  Future<PlaybackPrefs> build() => ref.watch(accountRepositoryProvider).playbackPrefs();

  Future<void> set(PlaybackPrefs Function(PlaybackPrefs) change) async {
    final next = change(state.value ?? const PlaybackPrefs());
    state = AsyncData(next);
    await ref.read(accountRepositoryProvider).savePlaybackPrefs(next);
  }
}
