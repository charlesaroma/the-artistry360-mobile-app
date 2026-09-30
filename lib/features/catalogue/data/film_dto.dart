import 'package:json_annotation/json_annotation.dart';

import '../domain/film.dart';

part 'film_dto.g.dart';

/// A title as `GET streaming/titles` sends it. Only this file knows the wire
/// format; `toEntity()` turns it into the domain's [Film].
@JsonSerializable()
class FilmDto {
  const FilmDto({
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
    this.format,
  });

  final String id;
  final String title;
  final String type;
  final String synopsis;
  final String description;
  final String poster;
  final String backdrop;
  final int? releaseYear;
  final String? ageRating;
  final List<String> advisories;
  final List<String> categoryIds;

  /// `series` for a series, absent for a film.
  final String? format;
  final AccessDto access;

  factory FilmDto.fromJson(Map<String, dynamic> json) => _$FilmDtoFromJson(json);
  Map<String, dynamic> toJson() => _$FilmDtoToJson(this);

  Film toEntity() => Film(
        id: id,
        title: title,
        type: type,
        synopsis: synopsis,
        description: description,
        poster: poster,
        backdrop: backdrop,
        releaseYear: releaseYear,
        ageRating: ageRating,
        advisories: advisories,
        categoryIds: categoryIds,
        isSeries: format == 'series',
        access: access.toTier(),
      );
}

@JsonSerializable()
class AccessDto {
  const AccessDto({required this.tier});

  /// `free`, `subscription` or `ppv` on the wire.
  final String tier;

  factory AccessDto.fromJson(Map<String, dynamic> json) => _$AccessDtoFromJson(json);
  Map<String, dynamic> toJson() => _$AccessDtoToJson(this);

  /// An unknown tier locks the title rather than opening it.
  AccessTier toTier() => switch (tier) {
        'free' => AccessTier.free,
        'ppv' => AccessTier.payPerView,
        _ => AccessTier.subscription,
      };
}
