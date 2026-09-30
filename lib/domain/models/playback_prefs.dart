// ─── Playback Prefs ───────────────────────────────────────────────
// Player settings a member changes from the Account tab. Pure Dart.

/// Player settings. They live on this device, like the web's (PlaybackPanel):
/// the same switches also sit under the player.
/// How big subtitles are drawn.
enum CaptionSize {
  small(15),
  medium(19),
  large(24);

  const CaptionSize(this.points);
  final double points;
}

class PlaybackPrefs {
  const PlaybackPrefs({
    this.autoNext = true,
    this.autoSkip = false,
    this.subtitles = false,
    this.dataSaver = false,
    this.wifiOnly = false,
    this.captionSize = CaptionSize.medium,
  });

  /// When an episode or film ends, the next starts after a countdown.
  final bool autoNext;

  /// Series jump past the opening titles.
  final bool autoSkip;

  /// Start every title with English subtitles, where there are some.
  final bool subtitles;

  /// Up to 480p, about a third of the data of HD.
  final bool dataSaver;

  /// Ask before playing on mobile data.
  final bool wifiOnly;
  final CaptionSize captionSize;

  PlaybackPrefs copyWith({bool? autoNext, bool? autoSkip, bool? subtitles, bool? dataSaver, bool? wifiOnly, CaptionSize? captionSize}) => PlaybackPrefs(
        autoNext: autoNext ?? this.autoNext,
        autoSkip: autoSkip ?? this.autoSkip,
        subtitles: subtitles ?? this.subtitles,
        dataSaver: dataSaver ?? this.dataSaver,
        wifiOnly: wifiOnly ?? this.wifiOnly,
        captionSize: captionSize ?? this.captionSize,
      );
}
