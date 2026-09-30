// ─── Playback Repository ──────────────────────────────────────────
import 'package:artistry360_stream/domain/models/playback_grant.dart';

/// Permission to play. The server checks the member's access and answers
/// with a short-lived grant, or `Locked`. Where to resume comes from the library.
abstract interface class PlaybackRepository {
  Future<PlaybackGrant> start(String titleId, {String? episodeId});
}
