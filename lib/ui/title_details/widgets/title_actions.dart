// ─── Title Actions ────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/paywall_sheet.dart';
import 'package:artistry360_stream/ui/core/ui/rate_buttons.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/view_models/title_details_viewmodel.dart';

/// The big Play (or Resume, or Continue S1:E3), then rate, My List and share.
/// A title the member can't watch yet offers the way in: rent it, or pick
/// a plan, through the store (docs/01-app-plan.md, section 2).
class TitleActions extends ConsumerWidget {
  const TitleActions(this.film, {super.key});
  final Film film;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(playActionProvider(film));
    final saved = ref.watch(myLibraryProvider.select((l) => l.value?.onList(film.id) ?? false));
    final rent = film.access == AccessTier.payPerView;
    final price = ref.watch(storeCatalogProvider.select((c) => rent ? c.value?.films[film.id]?.quoteAt(DateTime.now()).priceLabel : null));

    Future<void> play({bool fromStart = false}) async {
      if (!action.allowed && !await showPaywall(context, film)) return;
      if (context.mounted) context.push(Routes.watch(film.id, episodeId: action.episodeId, fromStart: fromStart));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // ── Play, or the way in ──
      AppButton.light(
        large: true,
        label: action.allowed ? action.label : (rent ? (price == null ? 'Rent to watch' : 'Rent · $price') : 'Subscribe to watch'),
        icon: action.allowed ? Icons.play_arrow_rounded : Icons.lock_open_rounded,
        expand: true,
        onPressed: play,
      ),
      if (action.allowed && action.resumes) ...[
        const SizedBox(height: AppSpace.sm),
        AppButton.glass(label: 'Start over', icon: Icons.replay_rounded, expand: true, onPressed: () => play(fromStart: true)),
      ],
      if (!action.allowed) ...[
        const SizedBox(height: AppSpace.sm),
        Text(rent ? 'Watch for 24 hours from when you pay.' : 'Included with every plan, with no ads.', style: AppText.small, textAlign: TextAlign.center),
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
