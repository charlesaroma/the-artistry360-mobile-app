// ─── Title Stage ──────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/app_chip.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';
import 'package:artistry360_stream/ui/core/ui/film_grain.dart';
import 'package:artistry360_stream/ui/core/ui/ken_burns.dart';
import 'package:artistry360_stream/ui/core/ui/meta_line.dart';
import 'package:artistry360_stream/ui/core/ui/stagger.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';

/// The top of the title page: the backdrop drifting behind film grain, a
/// back button, then the genres, title, facts, the story in brief and the
/// [actions] (Play and friends), all over the picture as it fades to black.
/// It grows with its content, so nothing is ever cut or overlapped.
class TitleStage extends ConsumerWidget {
  const TitleStage(this.film, {super.key, required this.actions});
  final Film film;
  final Widget actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.sizeOf(context);
    final tax = ref.watch(taxonomyProvider).value;
    final genres = [for (final id in film.categoryIds) ?tax?.categoryName(id)].where((n) => n.isNotEmpty).toList();
    final type = tax?.typeName(film.type) ?? '';
    final seasons = film.seasons.length;
    final length = film.isSeries ? (seasons == 0 ? '' : '$seasons season${seasons == 1 ? '' : 's'}') : formatDuration(film.durationSeconds);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: (size.height * 0.8).clamp(560, 860)),
      child: Stack(
        alignment: AlignmentDirectional.bottomStart,
        children: [
          // ── Backdrop: fully black by the time it reaches Play ──
          Positioned.fill(
            child: RepaintBoundary(
              child: KenBurns(child: AppImage(film.heroImage, decodeWidth: size.width)),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: FilmGrain())),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x99000000), Color(0x00000000), Color(0xB3000000), AppColors.surface, AppColors.surface],
                    stops: [0, 0.22, 0.5, 0.78, 1],
                  ),
                ),
              ),
            ),
          ),
          // ── Copy, then the actions ──
          Padding(
            padding: EdgeInsets.fromLTRB(AppSpace.screen, MediaQuery.paddingOf(context).top + 96, AppSpace.screen, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.readable),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (genres.isNotEmpty)
                    Stagger(
                      index: 0,
                      child: Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [for (final g in genres) AppChip(label: g)],
                      ),
                    ),
                  const SizedBox(height: AppSpace.md),
                  Stagger(
                    index: 1,
                    offset: 28,
                    child: Semantics(
                      header: true,
                      // Long titles step down a size so they never run to three lines.
                      child: Text(
                        film.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: film.title.length > 24 ? AppText.title : AppText.display.copyWith(fontSize: 38),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Stagger(
                    index: 2,
                    child: MetaLine(
                      likedPercent: likedPercent(film.ratings),
                      parts: [
                        if (type.isNotEmpty) type,
                        if (film.releaseYear != null) '${film.releaseYear}',
                        if (length.isNotEmpty) length,
                        if (film.language.isNotEmpty) film.language,
                      ],
                      ageRating: film.ageRating,
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Stagger(index: 3, child: Text(film.synopsis, style: AppText.lead.copyWith(fontSize: 15))),
                  const SizedBox(height: AppSpace.xl),
                  Stagger(index: 4, child: actions),
                ],
              ),
            ),
          ),
          // ── Back ──
          Positioned(
            top: MediaQuery.paddingOf(context).top + AppSpace.sm,
            left: AppSpace.md,
            child: AppIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Back', onPressed: () => Navigator.of(context).maybePop()),
          ),
        ],
      ),
    );
  }
}
