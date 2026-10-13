// ─── Film ─────────────────────────────────────────────────────────
// A film, series, short, documentary or behind-the-scenes piece, as the app thinks
// of it. Named `Film` to stay clear of Flutter's `Title` widget. Pure Dart.

/// One title in the catalogue.
class Film {
  const Film({
    required this.id,
    required this.title,
    required this.type,
    required this.synopsis,
    required this.poster,
    required this.access,
    this.backdrop = '',
    this.description = '',
    this.language = '',
    this.releaseYear,
    this.releaseAt,
    this.ageRating,
    this.advisories = const [],
    this.categoryIds = const [],
    this.cast = const [],
    this.crew = const [],
    this.durationSeconds = 0,
    this.trailerUrl,
    this.captions = const [],
    this.seasons = const [],
    this.ratings,
    this.views = 0,
    this.featured = false,
    this.isSeries = false,
  });

  final String id;
  final String title;

  /// A video type id: film, short, class, documentary, bts, series.
  final String type;
  final String synopsis;
  final String description;
  final String poster;
  final String backdrop;
  final String language;
  final int? releaseYear;
  final DateTime? releaseAt;

  /// G, PG, 13+, 16+ or 18+.
  final String? ageRating;

  /// Content warnings shown with the rating (Violence, Language…).
  final List<String> advisories;
  final List<String> categoryIds;
  final List<Credit> cast;
  final List<Credit> crew;

  /// The film's length; 0 for a series (see [seasons]).
  final int durationSeconds;

  /// A ready trailer's stream, if there is one.
  final String? trailerUrl;
  final List<Caption> captions;
  final List<Season> seasons;
  final Ratings? ratings;
  final int views;
  final bool featured;

  /// A series, even before any episode is out.
  final bool isSeries;
  final AccessTier access;


  /// The wide image, falling back to the poster.
  String get heroImage => backdrop.isEmpty ? poster : backdrop;
}

/// Who may watch a title. The server makes the final call at playback.
enum AccessTier {
  /// Any signed-in member, with ads.
  free,
  subscription,

  /// Bought one at a time on the web.
  payPerView,
}

class Credit {
  const Credit({required this.name, required this.role});
  final String name;
  final String role;
}

class Caption {
  const Caption({required this.lang, required this.label, required this.src});
  final String lang;
  final String label;

  /// A WebVTT file; may be site-relative (the player resolves it).
  final String src;
}

/// How members rated a title: love this, I like this, not for me.
class Ratings {
  const Ratings({required this.love, required this.like, required this.meh});
  final int love;
  final int like;
  final int meh;
}

class Season {
  const Season({required this.number, required this.title, required this.episodes});
  final int number;
  final String title;
  final List<Episode> episodes;
}

class Episode {
  const Episode({
    required this.id,
    required this.number,
    required this.seasonNumber,
    required this.title,
    this.synopsis = '',
    this.still = '',
    this.durationSeconds = 0,
    this.ready = true,
    this.releaseAt,
    this.intro,
  });

  final String id;
  final int number;
  final int seasonNumber;
  final String title;
  final String synopsis;
  final String still;
  final int durationSeconds;

  /// The video has finished processing.
  final bool ready;
  final DateTime? releaseAt;

  /// Where the opening titles run, for Skip intro.
  final Intro? intro;

  /// "S1:E2".
  String get label => 'S$seasonNumber:E$number';
}

class Intro {
  const Intro({required this.start, required this.end});
  final double start;
  final double end;
}
