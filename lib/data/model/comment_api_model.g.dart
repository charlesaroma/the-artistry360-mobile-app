// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentApiModel _$CommentApiModelFromJson(Map<String, dynamic> json) =>
    CommentApiModel(
      id: json['id'] as String,
      author: AuthorApiModel.fromJson(json['author'] as Map<String, dynamic>),
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      spoiler: json['spoiler'] as bool? ?? false,
      likes: (json['likes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$CommentApiModelToJson(CommentApiModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'body': instance.body,
      'spoiler': instance.spoiler,
      'likes': instance.likes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

AuthorApiModel _$AuthorApiModelFromJson(Map<String, dynamic> json) =>
    AuthorApiModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$AuthorApiModelToJson(AuthorApiModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
