// ─── Browse ───────────────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/film.dart';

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
