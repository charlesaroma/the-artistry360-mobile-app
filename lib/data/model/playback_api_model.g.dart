// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaybackApiModel _$PlaybackApiModelFromJson(Map<String, dynamic> json) =>
    PlaybackApiModel(
      url: json['url'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      captions:
          (json['captions'] as List<dynamic>?)
              ?.map(
                (e) => GrantCaptionApiModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      intro: json['intro'] == null
          ? null
          : GrantIntroApiModel.fromJson(json['intro'] as Map<String, dynamic>),
      adBreaks:
          (json['adBreaks'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [],
    );

GrantCaptionApiModel _$GrantCaptionApiModelFromJson(
  Map<String, dynamic> json,
) => GrantCaptionApiModel(
  lang: json['lang'] as String,
  label: json['label'] as String,
  src: json['src'] as String,
);

GrantIntroApiModel _$GrantIntroApiModelFromJson(Map<String, dynamic> json) =>
    GrantIntroApiModel(
      start: (json['start'] as num).toDouble(),
      end: (json['end'] as num).toDouble(),
    );
