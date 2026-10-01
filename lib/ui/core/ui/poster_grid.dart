// ─── Poster Grid ──────────────────────────────────────────────────
import 'package:flutter/widgets.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/poster_card.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';

/// A sliver grid of posters: columns come from the width (about 150 dp
/// each: 2 on small phones, 3 on most, more on tablets), never a fixed count.
class SliverPosterGrid extends StatelessWidget {
  const SliverPosterGrid(this.films, {super.key});
  final List<Film> films;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      sliver: SliverLayoutBuilder(builder: (context, c) {
        const gap = AppSpace.md;
        final minWidth = isTablet(context) ? 176.0 : 150.0;
        final columns = ((c.crossAxisExtent + gap) / (minWidth + gap)).floor().clamp(2, 8);
        final width = (c.crossAxisExtent - gap * (columns - 1)) / columns;
        return SliverGrid.builder(
          itemCount: films.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: gap,
            mainAxisSpacing: AppSpace.lg,
            mainAxisExtent: PosterCard.heightFor(width),
          ),
          itemBuilder: (_, i) => TitlePoster(films[i]),
        );
      }),
    );
  }
}
