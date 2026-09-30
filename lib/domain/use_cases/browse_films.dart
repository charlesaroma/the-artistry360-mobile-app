// ─── Browse Films ─────────────────────────────────────────────────
// The Films page's tabs, filters and sorting, ported from the stream site's
// utils/catalog.js so the app and the site list titles the same way.
// Pure Dart, tested in test/domain/use_cases/browse_films_test.dart.
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';

/// A Films tab. Each covers one or more video types; All covers everything,
/// including types the Studio adds later.
class FilmTab {
  const FilmTab(this.id, this.label, [this.types]);
  final String id;
  final String label;
  final List<String>? types;

  bool contains(Film f) => types == null || types!.contains(f.type);
}

const filmTabs = [
  FilmTab('', 'All'),
  FilmTab('films', 'Films', ['film']),
  FilmTab('series', 'Series', ['series']),
  FilmTab('shorts', 'Shorts', ['short']),
  FilmTab('classes', 'Classes', ['class']),
  FilmTab('documentaries', 'Documentaries', ['documentary']),
  FilmTab('bts', 'Behind the Scenes', ['bts']),
];

FilmTab tabOf(String? id) => filmTabs.where((t) => t.id == id).firstOrNull ?? filmTabs.first;

/// The tab that shows a video type (for a Home row's "See all").
FilmTab tabForType(String type) => filmTabs.where((t) => t.types?.contains(type) ?? false).firstOrNull ?? filmTabs.first;

enum FilmSort {
  newest('Newest'),
  popular('Most watched'),
  az('A–Z');

  const FilmSort(this.label);
  final String label;
}

/// Access filter labels, by the wire id used in links (`free`, `subscription`, `ppv`).
const accessLabels = {'free': 'Free', 'subscription': 'Subscribers', 'ppv': 'Pay-per-view'};

String accessId(AccessTier t) => switch (t) {
      AccessTier.free => 'free',
      AccessTier.subscription => 'subscription',
      AccessTier.payPerView => 'ppv',
    };

/// What the Films page is showing. Lives in the URL (/films?tab=&genre=…),
/// so Home's "See all" and shared links land on the same view.
class FilmFilter {
  const FilmFilter({this.tab = '', this.genres = const [], this.access = const [], this.sort = FilmSort.newest});

  final String tab;

  /// Category ids; a title matches if it has any of them.
  final List<String> genres;

  /// Access ids (`free`, `subscription`, `ppv`); any of them.
  final List<String> access;
  final FilmSort sort;

  /// Genre or access chosen: the page shows a grid instead of the featured view.
  bool get isFiltered => genres.isNotEmpty || access.isNotEmpty;

  FilmFilter copyWith({String? tab, List<String>? genres, List<String>? access, FilmSort? sort}) =>
      FilmFilter(tab: tab ?? this.tab, genres: genres ?? this.genres, access: access ?? this.access, sort: sort ?? this.sort);

  FilmFilter cleared() => FilmFilter(tab: tab, sort: sort);

  @override
  bool operator ==(Object other) =>
      other is FilmFilter && other.tab == tab && other.sort == sort && _same(other.genres, genres) && _same(other.access, access);

  @override
  int get hashCode => Object.hash(tab, sort, Object.hashAllUnordered(genres), Object.hashAllUnordered(access));

  static bool _same(List<String> a, List<String> b) => a.length == b.length && a.toSet().containsAll(b);
}

/// The titles [filter] shows, in its order.
List<Film> applyFilter(List<Film> films, FilmFilter filter) {
  final tab = tabOf(filter.tab);
  final out = films
      .where(tab.contains)
      .where((f) => filter.genres.isEmpty || f.categoryIds.any(filter.genres.contains))
      .where((f) => filter.access.isEmpty || filter.access.contains(accessId(f.access)))
      .toList();
  DateTime released(Film f) => f.releaseAt ?? DateTime(f.releaseYear ?? 1970);
  out.sort(switch (filter.sort) {
    FilmSort.newest => (a, b) => released(b).compareTo(released(a)),
    FilmSort.popular => (a, b) => b.views.compareTo(a.views),
    FilmSort.az => (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
  });
  return out;
}

/// Genres worth offering for these titles: the categories they actually use,
/// so Films offers Drama and Comedy and Classes offers Masterclass.
List<Tag> genresFor(List<Film> films, List<Tag> categories) {
  final used = {for (final f in films) ...f.categoryIds};
  return categories.where((c) => used.contains(c.id)).toList();
}

/// A tab's lead title: the Studio's featured pick, else the most watched.
Film? featuredIn(List<Film> films) =>
    films.where((f) => f.featured).firstOrNull ?? ([...films]..sort((a, b) => b.views.compareTo(a.views))).firstOrNull;
