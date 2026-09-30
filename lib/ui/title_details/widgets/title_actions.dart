// ─── Title Actions ────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/view_models/title_details_viewmodel.dart';

/// The big Play (or Resume, or Continue S1:E3), then rate, My List and share.
/// A title the member can't watch yet says so plainly; buying it arrives
/// with in-app payments (docs/01-app-plan.md, section 2).
class TitleActions extends ConsumerWidget {
  const TitleActions(this.film, {super.key});
  final Film film;

  static const lockedMessage = "This title isn't included in your plan.";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(playActionProvider(film));
    final saved = ref.watch(myLibraryProvider.select((l) => l.value?.onList(film.id) ?? false));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // ── Play ──
      AppButton.light(
        label: action.label,
        icon: action.allowed ? Icons.play_arrow_rounded : Icons.lock_outline_rounded,
        expand: true,
        onPressed: action.allowed ? () => context.push(Routes.watch(film.id, episodeId: action.episodeId)) : null,
      ),
      if (!action.allowed) ...[
        const SizedBox(height: AppSpace.sm),
        Text(lockedMessage, style: AppText.small, textAlign: TextAlign.center),
      ],
      const SizedBox(height: AppSpace.lg),
      // ── Rate · My List · Share ──
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        RateButtons(titleId: film.id),
        Row(children: [
          AppIconButton(
            icon: saved ? Icons.check_rounded : Icons.add_rounded,
            tooltip: saved ? 'Remove from My List' : 'Add to My List',
            selected: saved,
            onPressed: () => toggleMyList(context, ref, film),
          ),
          const SizedBox(width: AppSpace.sm),
          Builder(
            builder: (button) => AppIconButton(
              icon: Icons.ios_share_rounded,
              tooltip: 'Share',
              onPressed: () {
                final box = button.findRenderObject() as RenderBox?;
                SharePlus.instance.share(ShareParams(
                  uri: WebLinks.title(film.id),
                  title: film.title,
                  // iPad needs to know where the share sheet points from.
                  sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                ));
              },
            ),
          ),
        ]),
      ]),
    ]);
  }
}

/// I like this, Love this!, Not for me: thumbs up first, as on the web.
/// Tapping the chosen one again clears it.
class RateButtons extends ConsumerWidget {
  const RateButtons({super.key, required this.titleId});
  final String titleId;

  static const _options = [
    (Rating.like, Icons.thumb_up_alt_outlined, Icons.thumb_up_alt_rounded, 'I like this'),
    (Rating.love, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Love this!'),
    (Rating.meh, Icons.thumb_down_alt_outlined, Icons.thumb_down_alt_rounded, 'Not for me'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(myLibraryProvider.select((l) => l.value?.ratings[titleId]));
    return Semantics(
      container: true,
      label: 'Rate this title',
      child: Row(children: [
        for (final (rating, icon, on, label) in _options) ...[
          AppIconButton(
            icon: current == rating ? on : icon,
            tooltip: label,
            selected: current == rating,
            onPressed: () async {
              try {
                await ref.read(myLibraryProvider.notifier).rate(titleId, rating);
              } on Failure catch (e) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
              }
            },
          ),
          const SizedBox(width: AppSpace.sm),
        ],
      ]),
    );
  }
}
