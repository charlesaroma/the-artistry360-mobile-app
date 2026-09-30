// ─── Comment ──────────────────────────────────────────────────────
// A member's comment on a title. Pure Dart.

class Comment {
  const Comment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.body,
    required this.createdAt,
    this.spoiler = false,
    this.likes = 0,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String body;
  final DateTime createdAt;

  /// Covered until the reader taps to reveal it.
  final bool spoiler;
  final int likes;
}

/// The web's limit (commentsApi.ts, COMMENT_MAX).
const commentMax = 500;

/// Why a comment can't be posted yet, or null when it can. The server checks
/// again; this only saves a round trip.
String? commentProblem(String body) {
  final t = body.trim();
  if (t.isEmpty) return 'Write something first.';
  if (t.length > commentMax) return 'Keep it under $commentMax characters.';
  return null;
}
