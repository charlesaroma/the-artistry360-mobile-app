/// A film, short, class replay or series. Named `Film` in Dart to stay clear
/// of Flutter's `Title` widget. Pure Dart.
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
    this.releaseYear,
    this.ageRating,
    this.advisories = const [],
    this.categoryIds = const [],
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
  final int? releaseYear;

  /// G, PG, 13+, 16+ or 18+.
  final String? ageRating;

  /// Content warnings shown with the rating (Violence, Language…).
  final List<String> advisories;
  final List<String> categoryIds;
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
