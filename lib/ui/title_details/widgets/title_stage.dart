// ─── Title Stage ──────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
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
/// back button, the genres, the title, its facts and the story in brief.
class TitleStage extends ConsumerWidget {
  const TitleStage(this.film, {super.key});
  final Film film;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.sizeOf(context);
    final tax = ref.watch(taxonomyProvider).value;
    final genres = [for (final id in film.categoryIds) ?tax?.categoryName(id)].where((n) => n.isNotEmpty).toList();
    final type = tax?.typeName(film.type) ?? '';
    final seasons = film.seasons.length;
    final length = film.isSeries ? (seasons == 0 ? '' : '$seasons season${seasons == 1 ? '' : 's'}') : formatDuration(film.durationSeconds);

    return SizedBox(
      height: (size.height * 0.66).clamp(460, 720),
      child: Stack(fit: StackFit.expand, children: [
        // ── Backdrop ──
        RepaintBoundary(child: KenBurns(child: AppImage(film.heroImage, decodeWidth: size.width))),
        const IgnorePointer(child: FilmGrain()),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x00000000), Color(0x8C000000), AppColors.surface],
                stops: [0, 0.25, 0.6, 1],
              ),
            ),
          ),
        ),
        // ── Back ──
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppSpace.sm,
          left: AppSpace.md,
          child: AppIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Back', onPressed: () => Navigator.of(context).maybePop()),
        ),
        // ── Copy ──
        Positioned(
          left: AppSpace.screen,
          right: AppSpace.screen,
          bottom: AppSpace.lg,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            if (genres.isNotEmpty)
              Stagger(index: 0, child: Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, children: [for (final g in genres) AppChip(label: g)])),
            const SizedBox(height: AppSpace.md),
            Stagger(
              index: 1,
              offset: 28,
              child: Semantics(
                header: true,
                // Long titles step down a size so they never run to three lines.
                child: Text(film.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: film.title.length > 24 ? AppText.title : AppText.display.copyWith(fontSize: 38)),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Stagger(
              index: 2,
              child: MetaLine(
                likedPercent: likedPercent(film.ratings),
                parts: [if (type.isNotEmpty) type, if (film.releaseYear != null) '${film.releaseYear}', if (length.isNotEmpty) length, if (film.language.isNotEmpty) film.language],
                ageRating: film.ageRating,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Stagger(index: 3, child: Text(film.synopsis, style: AppText.lead.copyWith(fontSize: 15))),
          ]),
        ),
      ]),
    );
  }
}
