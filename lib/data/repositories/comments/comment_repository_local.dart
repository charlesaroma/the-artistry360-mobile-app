// ─── Comments (demo) ──────────────────────────────────────────────
import 'package:artistry360_stream/data/model/comment_api_model.dart';
import 'package:artistry360_stream/data/repositories/comments/comment_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/comment.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';

/// Seeded from assets/demo/comments.json and kept in memory for the run,
/// with the server's rules: sign in to write, delete only your own.
class CommentRepositoryLocal implements CommentRepository {
  CommentRepositoryLocal(this._currentMember);

  /// Who is signed in, or null.
  final Member? Function() _currentMember;
  Member? get _member => _currentMember();

  static Map<String, List<Comment>>? _threads;
  static final _likes = <String, Set<String>>{};

  Future<Map<String, List<Comment>>> _all() async => _threads ??= {
        for (final e in (await loadDemoJson('comments') as Map<String, dynamic>).entries)
          e.key: [for (final j in e.value as List) CommentApiModel.fromJson(j as Map<String, dynamic>).toEntity()],
      };

  Member _signedIn() => _member ?? (throw const Unauthorized('Sign in to join the conversation.'));

  Future<List<Comment>> _thread(String titleId) async => (await _all())[titleId] ??= [];

  @override
  Future<List<Comment>> list(String titleId) async {
    await demoLatency(200);
    return [...await _thread(titleId)]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Set<String>> liked() async => {...?_likes[_member?.id]};

  @override
  Future<Comment> post(String titleId, {required String body, required bool spoiler}) async {
    final me = _signedIn();
    if (commentProblem(body) case final problem?) throw Invalid(problem);
    await demoLatency();
    final c = Comment(
      id: 'c_${DateTime.now().microsecondsSinceEpoch}',
      authorId: me.id,
      authorName: me.name,
      body: body.trim(),
      spoiler: spoiler,
      createdAt: DateTime.now(),
    );
    (await _thread(titleId)).add(c);
    return c;
  }

  @override
  Future<void> toggleLike(String titleId, String commentId) async {
    final me = _signedIn();
    final mine = _likes.putIfAbsent(me.id, () => {});
    final thread = await _thread(titleId);
    final i = thread.indexWhere((c) => c.id == commentId);
    if (i < 0) throw const NotFound('That comment was removed.');
    final c = thread[i];
    final liking = mine.add(commentId);
    if (!liking) mine.remove(commentId);
    thread[i] = Comment(
      id: c.id,
      authorId: c.authorId,
      authorName: c.authorName,
      body: c.body,
      spoiler: c.spoiler,
      createdAt: c.createdAt,
      likes: c.likes + (liking ? 1 : -1),
    );
  }

  @override
  Future<void> report(String titleId, String commentId) async {
    _signedIn();
    await demoLatency(200);
  }

  @override
  Future<void> delete(String titleId, String commentId) async {
    final me = _signedIn();
    final thread = await _thread(titleId);
    final c = thread.where((c) => c.id == commentId).firstOrNull;
    if (c == null) return;
    if (c.authorId != me.id) throw const Invalid('You can only delete your own comments.');
    thread.remove(c);
  }
}
