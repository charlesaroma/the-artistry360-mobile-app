// ─── Comments Section ─────────────────────────────────────────────
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/comment.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/view_models/comments_viewmodel.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// Members talking about the title, as on the web: write (500 characters,
/// optional spoiler cover), like, report, or delete your own.
class CommentsSection extends ConsumerWidget {
  const CommentsSection({super.key, required this.titleId});
  final String titleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comments = ref.watch(commentsProvider(titleId));
    final count = comments.value?.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(header: true, child: Text(count == null || count == 0 ? 'Comments' : 'Comments · $count', style: AppText.heading)),
      const SizedBox(height: AppSpace.md),
      _Composer(titleId: titleId),
      const SizedBox(height: AppSpace.lg),
      comments.when(
        skipLoadingOnReload: true,
        loading: () => const Padding(padding: EdgeInsets.all(AppSpace.lg), child: Center(child: CircularProgressIndicator())),
        error: (e, _) => Text(e is Failure ? e.message : "Comments didn't load.", style: AppText.small),
        data: (list) => list.isEmpty
            ? Text('No comments yet. Be the first to say what you thought.', style: AppText.small)
            : Column(children: [for (final c in list) _CommentTile(titleId: titleId, comment: c)]),
      ),
    ]);
  }
}

// ── Write ──

class _Composer extends ConsumerStatefulWidget {
  const _Composer({required this.titleId});
  final String titleId;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  final _text = TextEditingController();
  bool _spoiler = false;
  bool _posting = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final problem = commentProblem(_text.text);
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _posting = true;
      _error = null;
    });
    try {
      await ref.read(commentsProvider(widget.titleId).notifier).post(body: _text.text, spoiler: _spoiler);
      _text.clear();
      if (mounted) FocusScope.of(context).unfocus();
      setState(() => _spoiler = false);
    } on Failure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: _text,
        minLines: 2,
        maxLines: 6,
        maxLength: commentMax,
        style: AppText.body,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: 'What did you think?', errorText: _error),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
      Row(children: [
        Expanded(
          child: SwitchListTile(
            value: _spoiler,
            onChanged: (v) => setState(() => _spoiler = v),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text('Contains spoilers', style: AppText.small),
          ),
        ),
        const SizedBox(width: AppSpace.md),
        AppButton(label: 'Post', loading: _posting, onPressed: _post),
      ]),
    ]);
  }
}

// ── Read ──

class _CommentTile extends ConsumerStatefulWidget {
  const _CommentTile({required this.titleId, required this.comment});
  final String titleId;
  final Comment comment;

  @override
  ConsumerState<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends ConsumerState<_CommentTile> {
  bool _revealed = false;
  bool _reported = false;

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } on Failure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.comment;
    final notifier = ref.read(commentsProvider(widget.titleId).notifier);
    final mine = ref.watch(sessionProvider.select((s) => s.value?.id)) == c.authorId;
    final liked = ref.watch(likedCommentsProvider.select((l) => l.value?.contains(c.id) ?? false));
    final hidden = c.spoiler && !_revealed;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.brand.withValues(alpha: 0.2),
          child: Text(c.authorName.isEmpty ? '?' : c.authorName[0].toUpperCase(), style: AppText.bodyStrong.copyWith(color: AppColors.brand)),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(mine ? '${c.authorName} (you)' : c.authorName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(fontSize: 14))),
              const SizedBox(width: AppSpace.sm),
              Text(timeAgo(c.createdAt), style: AppText.caption),
            ]),
            const SizedBox(height: AppSpace.xs),
            // ── Body, under a spoiler cover until tapped ──
            GestureDetector(
              onTap: hidden ? () => setState(() => _revealed = true) : null,
              child: Stack(children: [
                ImageFiltered(
                  enabled: hidden,
                  imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: ExcludeSemantics(excluding: hidden, child: Text(c.body, style: AppText.body.copyWith(fontSize: 15))),
                ),
                if (hidden)
                  Positioned.fill(
                    child: Center(
                      child: Semantics(
                        button: true,
                        label: 'Spoiler. Tap to show',
                        excludeSemantics: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.75), borderRadius: AppRadii.pillAll),
                          child: Text('Spoiler · tap to show', style: AppText.caption.copyWith(color: AppColors.textPrimary)),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            // ── Like · more ──
            Row(children: [
              TextButton.icon(
                onPressed: () => _run(() => notifier.toggleLike(c.id)),
                icon: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 18, color: liked ? AppColors.brand : AppColors.textMuted),
                label: Text('${c.likes}', style: AppText.caption.copyWith(color: liked ? AppColors.brand : AppColors.textMuted)),
                style: TextButton.styleFrom(minimumSize: const Size(48, 40), padding: const EdgeInsets.symmetric(horizontal: 8)),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'More',
                icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textMuted),
                color: AppColors.surfaceElevated,
                onSelected: (v) => switch (v) {
                  'delete' => _run(() => notifier.delete(c.id), done: 'Comment deleted'),
                  _ => _run(() => notifier.report(c.id), done: 'Reported. Thanks for letting us know.').then((_) => setState(() => _reported = true)),
                },
                itemBuilder: (_) => [
                  if (mine) const PopupMenuItem(value: 'delete', child: Text('Delete'))
                  else PopupMenuItem(value: 'report', enabled: !_reported, child: Text(_reported ? 'Reported' : 'Report')),
                ],
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
