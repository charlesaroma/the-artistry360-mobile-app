// ─── Comments Port ────────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/comment.dart';

/// Reading is open to all; writing needs a signed-in member (the server
/// checks the token). Bound in config/dependencies.dart.
abstract interface class CommentRepository {
  /// Newest first.
  Future<List<Comment>> list(String titleId);

  /// Ids of comments the signed-in member has liked (empty when signed out).
  Future<Set<String>> liked();

  Future<Comment> post(String titleId, {required String body, required bool spoiler});

  /// Likes, or takes the like back.
  Future<void> toggleLike(String titleId, String commentId);
  Future<void> report(String titleId, String commentId);

  /// The member's own comments only; the server refuses others.
  Future<void> delete(String titleId, String commentId);
}
