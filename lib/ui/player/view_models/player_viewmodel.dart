// ─── Player View Model ────────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/network_kind.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';
import 'package:artistry360_stream/ui/core/view_models/playback_settings_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'player_viewmodel.g.dart';

/// A grant for one film or episode, honouring Data saver. Auto-disposed with
/// the player, so a stream link never outlives the screen that asked for it.
@riverpod
Future<PlaybackGrant> playback(Ref ref, String titleId, {String? episodeId}) async {
  // Everything from `ref` before the first await: after it, this provider
  // may already be on its way out if nothing is listening.
  final repo = ref.watch(playbackRepositoryProvider);
  final prefs = ref.read(playbackSettingsProvider.future);
  return repo.start(titleId, episodeId: episodeId, dataSaver: (await prefs).dataSaver);
}

/// The title being played: its name, episodes, rating and intro times.
@riverpod
Future<Film> playerTitle(Ref ref, String id) {
  ref.watch(liveRevisionProvider(LiveEntity.titles));
  return ref.watch(titleRepositoryProvider).title(id);
}

/// A subtitle track's WebVTT text, keyed by its file.
@riverpod
Future<String> captionText(Ref ref, String src) =>
    ref.watch(playbackRepositoryProvider).captionText(Caption(lang: '', label: '', src: src));

/// What the player asks of the phone: a secure screen, keep-awake, the
/// recording check and the network type.
class PlayerDevice {
  const PlayerDevice({required this.secure, required this.keepAwake, required this.isCaptured, required this.network});
  final Future<void> Function(bool on) secure;
  final Future<void> Function(bool on) keepAwake;
  final Future<bool> Function() isCaptured;
  final Future<NetworkKind> Function() network;
}

@Riverpod(keepAlive: true)
PlayerDevice playerDevice(Ref ref) {
  final device = ref.watch(deviceServiceProvider);
  return PlayerDevice(secure: device.setSecure, keepAwake: device.keepAwake, isCaptured: device.isCaptured, network: device.networkType);
}

/// Titles whose brand sting has played this session: once per title, like
/// the web, so bingeing episodes doesn't repeat it.
@Riverpod(keepAlive: true)
class StingSeen extends _$StingSeen {
  @override
  Set<String> build() => const {};

  /// True the first time [titleId] asks this session.
  bool firstTime(String titleId) {
    if (state.contains(titleId)) return false;
    state = {...state, titleId};
    return true;
  }
}
