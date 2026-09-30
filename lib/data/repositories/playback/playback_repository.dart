// ─── Playback Repository ──────────────────────────────────────────
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';

/// Permission to play. The server checks the member's access and answers
/// with a short-lived grant, or `Locked`. Where to resume comes from the library.
abstract interface class PlaybackRepository {
  /// [dataSaver] asks for a stream capped at about 480p.
  Future<PlaybackGrant> start(String titleId, {String? episodeId, bool dataSaver = false});

  /// The WebVTT text of a subtitle track.
  Future<String> captionText(Caption caption);
}
