import 'film.dart';

/// One labelled row on Home.
class HomeRow {
  const HomeRow(this.label, this.films);
  final String label;
  final List<Film> films;
}

/// Home, from the catalogue: the hero, then rows. Empty rows are left out.
/// Until the API serves the Studio's row settings (`GET stream/site`), these
/// are the stream site's default rows. Pure Dart, tested.
class HomeLayout {
  const HomeLayout({required this.hero, required this.rows});
  final Film? hero;
  final List<HomeRow> rows;

  factory HomeLayout.from(List<Film> films) {
    final newest = [...films]..sort((a, b) => (b.releaseYear ?? 0).compareTo(a.releaseYear ?? 0));
    List<Film> ofType(String type) => films.where((f) => f.type == type).toList();
    final rows = [
      HomeRow('New releases', newest.take(10).toList()),
      HomeRow('Free to watch', films.where((f) => f.access == AccessTier.free).toList()),
      HomeRow('Films', ofType('film')),
      HomeRow('Series', films.where((f) => f.isSeries).toList()),
      HomeRow('Class replays', ofType('class')),
    ].where((r) => r.films.isNotEmpty).toList();
    // The hero is the newest title with wide artwork.
    final hero = newest.where((f) => f.backdrop.isNotEmpty).firstOrNull ?? newest.firstOrNull;
    return HomeLayout(hero: hero, rows: rows);
  }
}

/// Titles matching [query] in the title, synopsis or description, best first
/// (a title match beats a synopsis match). Case and accents on plain letters
/// don't matter. The API's `GET streaming/titles?q=` replaces this once live.
List<Film> searchFilms(List<Film> films, String query) {
  final q = _fold(query.trim());
  if (q.isEmpty) return const [];
  int score(Film f) {
    final t = _fold(f.title);
    if (t.startsWith(q)) return 3;
    if (t.contains(q)) return 2;
    if (_fold('${f.synopsis} ${f.description}').contains(q)) return 1;
    return 0;
  }

  final hits = films.where((f) => score(f) > 0).toList()..sort((a, b) => score(b).compareTo(score(a)));
  return hits;
}

String _fold(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[àáâä]'), 'a')
    .replaceAll(RegExp('[èéêë]'), 'e')
    .replaceAll(RegExp('[ìíîï]'), 'i')
    .replaceAll(RegExp('[òóôö]'), 'o')
    .replaceAll(RegExp('[ùúûü]'), 'u');
