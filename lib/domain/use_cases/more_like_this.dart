// ─── More Like This ───────────────────────────────────────────────
// Ported from the stream site's utils/similar.js. Pure Dart, tested.
import 'package:artistry360_stream/domain/models/film.dart';

/// Titles like [film]: the same type scores 2, each shared category 1.
/// Strongest overlap first, then most watched; unrelated titles are left out.
List<Film> moreLikeThis(Film film, List<Film> all, {int limit = 12}) {
  final cats = film.categoryIds.toSet();
  final scored = [
    for (final t in all)
      if (t.id != film.id) (t, (t.type == film.type ? 2 : 0) + t.categoryIds.where(cats.contains).length),
  ].where((x) => x.$2 > 0).toList()
    ..sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : b.$1.views.compareTo(a.$1.views));
  return [for (final (t, _) in scored.take(limit)) t];
}
