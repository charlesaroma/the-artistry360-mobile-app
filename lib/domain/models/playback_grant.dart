// ─── Playback ─────────────────────────────────────────────────────
// Permission to play one film or episode, granted by the server. Pure Dart.
import 'package:artistry360_stream/domain/models/film.dart';

/// What the player needs. The link is short-lived and signed for this
/// member; it is never stored or shared (docs/03, Security).
class PlaybackGrant {
  const PlaybackGrant({
    required this.url,
    required this.expiresAt,
    this.captions = const [],
    this.intro,
    this.adBreaks = const [],
  });

  /// The HLS stream (.m3u8).
  final String url;

  /// Ask again after this (on resume after a long pause, say).
  final DateTime expiresAt;
  final List<Caption> captions;

  /// For Skip intro, on episodes that have one.
  final Intro? intro;

  /// Seconds where an ad plays: free titles only.
  final List<double> adBreaks;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);
}
