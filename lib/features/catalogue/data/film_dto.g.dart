// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'film_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilmDto _$FilmDtoFromJson(Map<String, dynamic> json) => FilmDto(
  id: json['id'] as String,
  title: json['title'] as String,
  type: json['type'] as String,
  synopsis: json['synopsis'] as String,
  poster: json['poster'] as String,
  access: AccessDto.fromJson(json['access'] as Map<String, dynamic>),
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
);

Map<String, dynamic> _$FilmDtoToJson(FilmDto instance) => <String, dynamic>{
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

AccessDto _$AccessDtoFromJson(Map<String, dynamic> json) =>
    AccessDto(tier: json['tier'] as String);

Map<String, dynamic> _$AccessDtoToJson(AccessDto instance) => <String, dynamic>{
  'tier': instance.tier,
};
