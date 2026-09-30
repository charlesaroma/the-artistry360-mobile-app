// ─── Comments (API) ───────────────────────────────────────────────
import 'package:artistry360_stream/data/model/comment_api_model.dart';
import 'package:artistry360_stream/data/repositories/comments/comment_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/domain/models/comment.dart';

/// `streaming/titles/:id/comments` and `library/comment-likes`.
class CommentRepositoryRemote implements CommentRepository {
  CommentRepositoryRemote(this._api);
  final ApiClient _api;

  static String _base(String titleId) => '/streaming/titles/${Uri.encodeComponent(titleId)}/comments';
  static String _one(String titleId, String id) => '${_base(titleId)}/${Uri.encodeComponent(id)}';

  @override
  Future<List<Comment>> list(String titleId) => guard(() async => [
        for (final j in await _api.get<List<dynamic>>(_base(titleId))) CommentApiModel.fromJson(j as Map<String, dynamic>).toEntity(),
      ]);

  @override
  Future<Set<String>> liked() => guard(() async => {...(await _api.get<List<dynamic>>('/library/comment-likes')).cast<String>()});

  @override
  Future<Comment> post(String titleId, {required String body, required bool spoiler}) => guard(() async =>
      CommentApiModel.fromJson(await _api.post<Map<String, dynamic>>(_base(titleId), body: {'body': body.trim(), 'spoiler': spoiler})).toEntity());

  @override
  Future<void> toggleLike(String titleId, String commentId) => guard(() => _api.post<dynamic>('${_one(titleId, commentId)}/like'));

  @override
  Future<void> report(String titleId, String commentId) => guard(() => _api.post<dynamic>('${_one(titleId, commentId)}/report'));

  @override
  Future<void> delete(String titleId, String commentId) => guard(() => _api.delete<dynamic>(_one(titleId, commentId)));
}
