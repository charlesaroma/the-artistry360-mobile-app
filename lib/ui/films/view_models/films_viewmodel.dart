// ─── Films View Model ─────────────────────────────────────────────
// The Films tab's data for a [FilmFilter]. The filter itself lives in the
// URL (/films?tab=&genre=&access=&sort=), so this holds no state of its own.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';
import 'package:artistry360_stream/domain/use_cases/browse_films.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';

part 'films_viewmodel.g.dart';

/// Everything the Films screen draws for one filter.
class FilmsView {
  const FilmsView({required this.films, required this.featured, required this.genres, required this.genreRows});

  /// The titles the filter shows, sorted.
  final List<Film> films;

  /// The tab's lead title (unfiltered view only).
  final Film? featured;

  /// Genres worth offering in this tab.
  final List<Tag> genres;

  /// One row per genre, for the unfiltered view.
  final List<(Tag, List<Film>)> genreRows;
}

@riverpod
Future<FilmsView> filmsView(Ref ref, FilmFilter filter) async {
  final (all, taxonomy) = await (ref.watch(titlesProvider.future), ref.watch(taxonomyProvider.future)).wait;
  final inTab = all.where(tabOf(filter.tab).contains).toList();
  final genres = genresFor(inTab, taxonomy.categories);
  final shown = applyFilter(all, filter);
  return FilmsView(
    films: shown,
    featured: filter.isFiltered ? null : featuredIn(inTab),
    genres: genres,
    genreRows: filter.isFiltered
        ? const []
        : [
            for (final g in genres)
              if (shown.where((f) => f.categoryIds.contains(g.id)).toList() case final films when films.length >= 2) (g, films),
          ],
  );
}
