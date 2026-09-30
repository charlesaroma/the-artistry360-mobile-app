// ─── Sample Films ─────────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/film.dart';

/// A film with only what a test cares about set.
Film film(
  String id, {
  String title = 'Title',
  String type = 'film',
  AccessTier access = AccessTier.subscription,
  int? year,
  DateTime? releaseAt,
  int views = 0,
  bool featured = false,
  String backdrop = '',
  String synopsis = '',
  List<String> categoryIds = const [],
  List<Season> seasons = const [],
}) =>
    Film(
      id: id,
      title: title,
      type: type,
      synopsis: synopsis,
      poster: 'p',
      backdrop: backdrop,
      access: access,
      releaseYear: year,
      releaseAt: releaseAt,
      views: views,
      featured: featured,
      categoryIds: categoryIds,
      seasons: seasons,
      isSeries: seasons.isNotEmpty,
    );

/// A series with two seasons: S1 has three episodes out, S2 one out and one
/// scheduled for [later].
Film series({DateTime? later}) {
  Episode ep(int season, int n, {DateTime? at}) =>
      Episode(id: 's${season}e$n', number: n, seasonNumber: season, title: 'Episode $n', releaseAt: at, intro: const Intro(start: 4, end: 32));
  return film(
    'ttl_series',
    title: 'Campus Lights',
    type: 'series',
    seasons: [
      Season(number: 2, title: 'Season 2', episodes: [ep(2, 2, at: later ?? DateTime(2099)), ep(2, 1)]),
      Season(number: 1, title: 'Season 1', episodes: [ep(1, 1), ep(1, 2), ep(1, 3)]),
    ],
  );
}
