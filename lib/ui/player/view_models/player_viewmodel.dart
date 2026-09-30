// ─── Player View Model ────────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';

part 'player_viewmodel.g.dart';

/// A grant for one film or episode. Auto-disposed with the player, so a
/// stream link never outlives the screen that asked for it.
@riverpod
Future<PlaybackGrant> playback(Ref ref, String titleId, {String? episodeId}) =>
    ref.watch(playbackRepositoryProvider).start(titleId, episodeId: episodeId);
