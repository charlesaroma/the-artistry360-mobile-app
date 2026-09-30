// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LibraryApiModel _$LibraryApiModelFromJson(
  Map<String, dynamic> json,
) => LibraryApiModel(
  watchlist:
      (json['watchlist'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  progress: json['progress'] == null
      ? const ProgressBookApiModel()
      : ProgressBookApiModel.fromJson(json['progress'] as Map<String, dynamic>),
  ratings:
      (json['ratings'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
);

Map<String, dynamic> _$LibraryApiModelToJson(LibraryApiModel instance) =>
    <String, dynamic>{
      'watchlist': instance.watchlist,
      'progress': instance.progress,
      'ratings': instance.ratings,
    };

ProgressBookApiModel _$ProgressBookApiModelFromJson(
  Map<String, dynamic> json,
) => ProgressBookApiModel(
  titles:
      (json['titles'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, ProgressApiModel.fromJson(e as Map<String, dynamic>)),
      ) ??
      const {},
  episodes:
      (json['episodes'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, ProgressApiModel.fromJson(e as Map<String, dynamic>)),
      ) ??
      const {},
);

Map<String, dynamic> _$ProgressBookApiModelToJson(
  ProgressBookApiModel instance,
) => <String, dynamic>{
  'titles': instance.titles,
  'episodes': instance.episodes,
};

ProgressApiModel _$ProgressApiModelFromJson(Map<String, dynamic> json) =>
    ProgressApiModel(
      seconds: (json['seconds'] as num).toDouble(),
      duration: (json['duration'] as num).toDouble(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      episodeId: json['episodeId'] as String?,
      done: json['done'] as bool? ?? false,
    );

Map<String, dynamic> _$ProgressApiModelToJson(ProgressApiModel instance) =>
    <String, dynamic>{
      'seconds': instance.seconds,
      'duration': instance.duration,
      'updatedAt': instance.updatedAt.toIso8601String(),
      'episodeId': ?instance.episodeId,
      'done': instance.done,
    };
