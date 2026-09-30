import 'package:json_annotation/json_annotation.dart';

part 'film.g.dart';

/// A film, short, class replay or series, as `GET streaming/titles` returns it.
/// Named `Film` in Dart to stay clear of Flutter's own `Title` widget.
@JsonSerializable()
class Film {
  const Film({
    required this.id,
    required this.title,
    required this.type,
    required this.synopsis,
    required this.poster,
    this.backdrop = '',
    this.description = '',
    this.releaseYear,
    this.ageRating,
    this.advisories = const [],
    this.categoryIds = const [],
    this.format,
    required this.access,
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

  /// `series` for a series; null for a film.
  final String? format;
  final Access access;

  bool get isSeries => format == 'series';

  factory Film.fromJson(Map<String, dynamic> json) => _$FilmFromJson(json);
  Map<String, dynamic> toJson() => _$FilmToJson(this);
}

/// Who may watch. The server makes the final call when playback starts
/// (`POST streaming/playback`); the app only uses this to label things.
@JsonSerializable()
class Access {
  const Access({required this.tier});

  /// `free` (with ads), `subscription` or `ppv`.
  final String tier;

  factory Access.fromJson(Map<String, dynamic> json) => _$AccessFromJson(json);
  Map<String, dynamic> toJson() => _$AccessToJson(this);
}
