// ─── Comments View Model ──────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/comments/comment_repository.dart';
import 'package:artistry360_stream/domain/models/comment.dart';
import 'package:artistry360_stream/utils/cache_for.dart';

part 'comments_viewmodel.g.dart';

/// One title's comments, newest first. Refetched after every write, like
/// the web's invalidation, since other members post too.
@riverpod
class Comments extends _$Comments {
  CommentRepository get _repo => ref.read(commentRepositoryProvider);

  @override
  Future<List<Comment>> build(String titleId) {
    ref.cacheFor(const Duration(seconds: 30));
    return ref.watch(commentRepositoryProvider).list(titleId);
  }

  Future<void> post({required String body, required bool spoiler}) async {
    await _repo.post(titleId, body: body, spoiler: spoiler);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> delete(String commentId) async {
    await _repo.delete(titleId, commentId);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> toggleLike(String commentId) async {
    await _repo.toggleLike(titleId, commentId);
    if (!ref.mounted) return;
    ref.invalidate(likedCommentsProvider);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> report(String commentId) => _repo.report(titleId, commentId);
}

/// Ids of comments the member has liked.
@riverpod
Future<Set<String>> likedComments(Ref ref) => ref.watch(commentRepositoryProvider).liked();
