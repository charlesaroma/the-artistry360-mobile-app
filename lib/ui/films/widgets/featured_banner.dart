// ─── Featured Banner ──────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';
import 'package:artistry360_stream/ui/core/ui/ember_press.dart';
import 'package:artistry360_stream/ui/core/ui/ken_burns.dart';
import 'package:artistry360_stream/ui/core/ui/meta_line.dart';

/// The tab's lead title as a wide, slowly moving card.
class FeaturedBanner extends StatelessWidget {
  const FeaturedBanner(this.film, {super.key});
  final Film film;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Featured: ${film.title}',
      excludeSemantics: true,
      child: EmberPress(
        radius: AppRadii.stage,
        onTap: () => context.push(Routes.title(film.id)),
        child: ClipRRect(
          borderRadius: AppRadii.stageAll,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(fit: StackFit.expand, children: [
              LayoutBuilder(builder: (_, c) => KenBurns(child: AppImage(film.heroImage, decodeWidth: c.maxWidth))),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xE6000000)], stops: [0.35, 1]),
                ),
              ),
              Positioned(
                left: AppSpace.xl,
                right: AppSpace.xl,
                bottom: AppSpace.xl,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('FEATURED', style: AppText.eyebrow),
                  const SizedBox(height: AppSpace.xs),
                  Text(film.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.title),
                  const SizedBox(height: AppSpace.sm),
                  MetaLine(
                    likedPercent: likedPercent(film.ratings),
                    parts: [if (film.releaseYear != null) '${film.releaseYear}', if (!film.isSeries) formatDuration(film.durationSeconds)],
                    ageRating: film.ageRating,
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
