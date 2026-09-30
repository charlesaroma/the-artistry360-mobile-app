// ─── Library ──────────────────────────────────────────────────────
// The member's own things: My List, where they stopped, and how they rated
// titles. Pure Dart.

/// Where the member stopped in a film or an episode.
class Progress {
  const Progress({required this.seconds, required this.duration, required this.updatedAt, this.episodeId, this.done = false});

  final double seconds;
  final double duration;
  final DateTime updatedAt;

  /// For a series' title entry: the episode last watched.
  final String? episodeId;

  /// Watched to the end (the player marks it; the credits don't count).
  final bool done;

  double get fraction => duration <= 0 ? 0 : (seconds / duration).clamp(0, 1);

  /// Worth offering "Continue": started and more than 10 s left (web rule).
  bool get isUnfinished => !done && duration - seconds > 10;
}

/// Love this, I like this, not for me.
enum Rating { love, like, meh }

/// Everything in the library, loaded in one go.
class Library {
  const Library({this.watchlist = const [], this.progress = const {}, this.episodes = const {}, this.ratings = const {}});

  /// Title ids on My List, most recently added first.
  final List<String> watchlist;

  /// Progress per title id (for a series: the latest episode's).
  final Map<String, Progress> progress;

  /// Progress per episode id.
  final Map<String, Progress> episodes;
  final Map<String, Rating> ratings;

  static const empty = Library();

  bool onList(String titleId) => watchlist.contains(titleId);

  /// Unfinished titles, most recent first: the "Continue watching" row.
  List<String> get continueIds {
    final open = progress.entries.where((e) => e.value.isUnfinished).toList()
      ..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));
    return [for (final e in open) e.key];
  }

  /// Every watched title, most recent first: "Viewing activity".
  List<MapEntry<String, Progress>> get history =>
      progress.entries.toList()..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));

  Library copyWith({List<String>? watchlist, Map<String, Progress>? progress, Map<String, Progress>? episodes, Map<String, Rating>? ratings}) =>
      Library(
        watchlist: watchlist ?? this.watchlist,
        progress: progress ?? this.progress,
        episodes: episodes ?? this.episodes,
        ratings: ratings ?? this.ratings,
      );
}
