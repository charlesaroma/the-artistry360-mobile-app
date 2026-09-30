// ─── Comment DTO ──────────────────────────────────────────────────
// `GET streaming/titles/:id/comments` items (assets/demo/comments.json).
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/comment.dart';

part 'comment_api_model.g.dart';

@JsonSerializable()
class CommentApiModel {
  const CommentApiModel({required this.id, required this.author, required this.body, required this.createdAt, this.spoiler = false, this.likes = 0});
  final String id;
  final AuthorApiModel author;
  final String body;
  final bool spoiler;
  final int likes;
  final DateTime createdAt;

  factory CommentApiModel.fromJson(Map<String, dynamic> json) => _$CommentApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$CommentApiModelToJson(this);

  Comment toEntity() =>
      Comment(id: id, authorId: author.id, authorName: author.name, body: body, spoiler: spoiler, likes: likes, createdAt: createdAt);
}

@JsonSerializable()
class AuthorApiModel {
  const AuthorApiModel({required this.id, required this.name});
  final String id;
  final String name;

  factory AuthorApiModel.fromJson(Map<String, dynamic> json) => _$AuthorApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$AuthorApiModelToJson(this);
}
