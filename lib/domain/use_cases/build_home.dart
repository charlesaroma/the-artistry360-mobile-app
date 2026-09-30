// ─── Home Layout ──────────────────────────────────────────────────
// Home from the Studio's settings and the catalogue: the hero titles, then
// the rows. A port of the stream site's utils/rows.js. Pure Dart, tested.
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';

/// One row on Home, ready to draw.
class HomeRow {
  const HomeRow({required this.spec, required this.films});
  final RowSpec spec;
  final List<Film> films;

  String get label => spec.label;

  /// "Most watched" shows #1–10 badges.
  bool get ranked => spec.source == 'trending';

  /// "Continue watching" shows progress bars.
  bool get showsProgress => spec.source == 'continue';
}

class HomeLayout {
  const HomeLayout({required this.hero, required this.rows, required this.community});

  /// Hero titles, in the Studio's order; falls back to featured titles.
  final List<Film> hero;

  /// Rows with at least one title.
  final List<HomeRow> rows;
  final Community community;

  /// [continueIds] are unfinished titles, most recent first (from the library).
  factory HomeLayout.build(SiteConfig config, List<Film> films, {List<String> continueIds = const []}) {
    final byId = {for (final f in films) f.id: f};
    var hero = [for (final id in config.heroIds) ?byId[id]];
    if (hero.isEmpty) hero = films.where((f) => f.featured).take(5).toList();
    final rows = [
      for (final spec in config.rows) HomeRow(spec: spec, films: resolveRow(spec.source, films, continueIds: continueIds)),
    ].where((r) => r.films.isNotEmpty).toList();
    return HomeLayout(hero: hero, rows: rows, community: config.community);
  }
}

/// The titles a row [source] names.
List<Film> resolveRow(String source, List<Film> films, {List<String> continueIds = const []}) {
  DateTime released(Film f) => f.releaseAt ?? DateTime(f.releaseYear ?? 1970);
  switch (source) {
    case 'trending':
      return ([...films]..sort((a, b) => b.views.compareTo(a.views))).take(10).toList();
    case 'new':
      return ([...films]..sort((a, b) => released(b).compareTo(released(a)))).take(12).toList();
    case 'continue':
      final byId = {for (final f in films) f.id: f};
      return [for (final id in continueIds) ?byId[id]];
  }
  final i = source.indexOf(':');
  if (i < 0) return const [];
  final (kind, value) = (source.substring(0, i), source.substring(i + 1));
  return switch (kind) {
    'tier' => films.where((f) => _tierId(f.access) == value).toList(),
    'type' => films.where((f) => f.type == value).toList(),
    'category' => films.where((f) => f.categoryIds.contains(value)).toList(),
    _ => const [],
  };
}

String _tierId(AccessTier t) => switch (t) {
      AccessTier.free => 'free',
      AccessTier.subscription => 'subscription',
      AccessTier.payPerView => 'ppv',
    };
