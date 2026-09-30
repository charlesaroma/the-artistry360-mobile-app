// ─── Viewing Activity Screen ──────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// What the member watched and how they rated it. Removing a title also
/// takes it out of Continue watching.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(myLibraryProvider).value ?? Library.empty;
    final titles = {for (final t in ref.watch(titlesProvider).value ?? const []) t.id: t.title};
    final notifier = ref.read(myLibraryProvider.notifier);
    Future<void> run(Future<void> Function() action, String done) async {
      try {
        await action();
        if (context.mounted) say(context, done);
      } on Failure catch (e) {
        if (context.mounted) say(context, e.message);
      }
    }

    return AccountPage(title: 'Viewing activity', children: [
      AccountGroup(title: 'Watched', children: [
        if (library.history.isEmpty) const AccountTile(icon: Icons.history_rounded, title: 'Nothing watched yet'),
        for (final MapEntry(key: id, value: p) in library.history)
          AccountTile(
            icon: p.isUnfinished ? Icons.play_circle_outline_rounded : Icons.check_circle_outline_rounded,
            title: titles[id] ?? id,
            subtitle: '${timeAgo(p.updatedAt)} · ${p.isUnfinished ? '${(p.fraction * 100).round()}% watched' : 'Finished'}',
            trailing: IconButton(
              tooltip: 'Remove ${titles[id] ?? 'title'}',
              icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
              onPressed: () => run(() => notifier.removeProgress(id), 'Removed from your activity.'),
            ),
          ),
      ]),
      if (library.ratings.isNotEmpty)
        AccountGroup(title: 'Your ratings', children: [
          for (final MapEntry(key: id, value: r) in library.ratings.entries)
            AccountTile(
              icon: switch (r) {
                Rating.love => Icons.favorite_rounded,
                Rating.like => Icons.thumb_up_alt_rounded,
                Rating.meh => Icons.thumb_down_alt_rounded,
              },
              title: titles[id] ?? id,
              subtitle: switch (r) {
                Rating.love => 'Love this!',
                Rating.like => 'I like this',
                Rating.meh => 'Not for me',
              },
            ),
        ]),
      if (library.history.isNotEmpty)
        OutlinedButton(
          onPressed: () async {
            final ok = await confirmAction(context, title: 'Clear all activity?', message: 'Continue watching and your progress will be emptied. Your ratings and My List stay.', confirm: 'Clear', danger: true);
            if (ok) await run(notifier.clearProgress, 'Activity cleared.');
          },
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: AppColors.danger, shape: const StadiumBorder()),
          child: const Text('Clear all activity'),
        ),
    ]);
  }
}
