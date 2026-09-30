// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TitleApiModel _$TitleApiModelFromJson(Map<String, dynamic> json) =>
    TitleApiModel(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      poster: json['poster'] as String,
      access: AccessApiModel.fromJson(json['access'] as Map<String, dynamic>),
      synopsis: json['synopsis'] as String? ?? '',
      backdrop: json['backdrop'] as String? ?? '',
      description: json['description'] as String? ?? '',
      language: json['language'] as String? ?? '',
      releaseYear: (json['releaseYear'] as num?)?.toInt(),
      releaseAt: json['releaseAt'] == null
          ? null
          : DateTime.parse(json['releaseAt'] as String),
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
      cast:
          (json['cast'] as List<dynamic>?)
              ?.map((e) => CreditApiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      crew:
          (json['crew'] as List<dynamic>?)
              ?.map((e) => CreditApiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      format: json['format'] as String?,
      video: json['video'] == null
          ? null
          : VideoApiModel.fromJson(json['video'] as Map<String, dynamic>),
      trailer: json['trailer'] == null
          ? null
          : TrailerApiModel.fromJson(json['trailer'] as Map<String, dynamic>),
      captions:
          (json['captions'] as List<dynamic>?)
              ?.map((e) => CaptionApiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      seasons:
          (json['seasons'] as List<dynamic>?)
              ?.map((e) => SeasonApiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      ratings: json['ratings'] == null
          ? null
          : RatingsApiModel.fromJson(json['ratings'] as Map<String, dynamic>),
      views: (json['views'] as num?)?.toInt() ?? 0,
      featured: json['featured'] as bool? ?? false,
    );

AccessApiModel _$AccessApiModelFromJson(Map<String, dynamic> json) =>
    AccessApiModel(tier: json['tier'] as String);

VideoApiModel _$VideoApiModelFromJson(Map<String, dynamic> json) =>
    VideoApiModel(
      status: json['status'] as String? ?? 'none',
      duration: (json['duration'] as num?)?.toInt() ?? 0,
    );

TrailerApiModel _$TrailerApiModelFromJson(Map<String, dynamic> json) =>
    TrailerApiModel(
      status: json['status'] as String? ?? 'none',
      playbackUrl: json['playbackUrl'] as String?,
    );

CaptionApiModel _$CaptionApiModelFromJson(Map<String, dynamic> json) =>
    CaptionApiModel(
      lang: json['lang'] as String,
      label: json['label'] as String,
      src: json['src'] as String,
    );

CreditApiModel _$CreditApiModelFromJson(Map<String, dynamic> json) =>
    CreditApiModel(
      name: json['name'] as String,
      role: json['role'] as String? ?? '',
    );

RatingsApiModel _$RatingsApiModelFromJson(Map<String, dynamic> json) =>
    RatingsApiModel(
      love: (json['love'] as num?)?.toInt() ?? 0,
      like: (json['like'] as num?)?.toInt() ?? 0,
      meh: (json['meh'] as num?)?.toInt() ?? 0,
    );

SeasonApiModel _$SeasonApiModelFromJson(Map<String, dynamic> json) =>
    SeasonApiModel(
      number: (json['number'] as num).toInt(),
      title: json['title'] as String? ?? '',
      episodes:
          (json['episodes'] as List<dynamic>?)
              ?.map((e) => EpisodeApiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

EpisodeApiModel _$EpisodeApiModelFromJson(Map<String, dynamic> json) =>
    EpisodeApiModel(
      id: json['id'] as String,
      number: (json['number'] as num).toInt(),
      title: json['title'] as String? ?? '',
      synopsis: json['synopsis'] as String? ?? '',
      still: json['still'] as String? ?? '',
      video: json['video'] == null
          ? null
          : VideoApiModel.fromJson(json['video'] as Map<String, dynamic>),
      intro: json['intro'] == null
          ? null
          : IntroApiModel.fromJson(json['intro'] as Map<String, dynamic>),
      releaseAt: json['releaseAt'] == null
          ? null
          : DateTime.parse(json['releaseAt'] as String),
    );

IntroApiModel _$IntroApiModelFromJson(Map<String, dynamic> json) =>
    IntroApiModel(
      start: (json['start'] as num).toDouble(),
      end: (json['end'] as num).toDouble(),
    );

TagApiModel _$TagApiModelFromJson(Map<String, dynamic> json) =>
    TagApiModel(id: json['id'] as String, name: json['name'] as String);
