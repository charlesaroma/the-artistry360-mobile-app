// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'film.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Film _$FilmFromJson(Map<String, dynamic> json) => Film(
  id: json['id'] as String,
  title: json['title'] as String,
  type: json['type'] as String,
  synopsis: json['synopsis'] as String,
  poster: json['poster'] as String,
  backdrop: json['backdrop'] as String? ?? '',
  description: json['description'] as String? ?? '',
  releaseYear: (json['releaseYear'] as num?)?.toInt(),
  ageRating: json['ageRating'] as String?,
  advisories:
      (json['advisories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  categoryIds:
      (json['categoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  format: json['format'] as String?,
  access: Access.fromJson(json['access'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FilmToJson(Film instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'type': instance.type,
  'synopsis': instance.synopsis,
  'description': instance.description,
  'poster': instance.poster,
  'backdrop': instance.backdrop,
  'releaseYear': instance.releaseYear,
  'ageRating': instance.ageRating,
  'advisories': instance.advisories,
  'categoryIds': instance.categoryIds,
  'format': instance.format,
  'access': instance.access,
};

Access _$AccessFromJson(Map<String, dynamic> json) =>
    Access(tier: json['tier'] as String);

Map<String, dynamic> _$AccessToJson(Access instance) => <String, dynamic>{
  'tier': instance.tier,
};
