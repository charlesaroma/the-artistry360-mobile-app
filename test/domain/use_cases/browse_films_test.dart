import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';
import 'package:artistry360_stream/domain/use_cases/browse_films.dart';

import '../../../testing/models/films.dart';

void main() {
  final films = [
    film('a', title: 'Boda Nights', views: 90, releaseAt: DateTime(2026, 9), access: AccessTier.payPerView, categoryIds: ['cat_thriller']),
    film('b', title: 'Acting 101', type: 'class', views: 10, releaseAt: DateTime(2026, 1), access: AccessTier.free, categoryIds: ['cat_masterclass']),
    film('c', title: 'Kings & Queens', views: 50, releaseAt: DateTime(2025, 6), categoryIds: ['cat_drama'], featured: true),
    film('d', title: 'The Short', type: 'short', views: 5, releaseAt: DateTime(2024, 1), access: AccessTier.free, categoryIds: ['cat_drama']),
  ];
  List<String> ids(List<Film> f) => [for (final x in f) x.id];

  test('tabs pick their types; All shows everything, newest first', () {
    expect(ids(applyFilter(films, const FilmFilter())), ['a', 'b', 'c', 'd']);
    expect(ids(applyFilter(films, const FilmFilter(tab: 'films'))), ['a', 'c']);
    expect(ids(applyFilter(films, const FilmFilter(tab: 'classes'))), ['b']);
    expect(tabOf('nope').id, '', reason: 'unknown tab falls back to All');
    expect(tabForType('short').id, 'shorts');
  });

  test('genres and access match any chosen value', () {
    expect(ids(applyFilter(films, const FilmFilter(genres: ['cat_drama', 'cat_thriller']))), ['a', 'c', 'd']);
    expect(ids(applyFilter(films, const FilmFilter(access: ['free']))), ['b', 'd']);
    expect(ids(applyFilter(films, const FilmFilter(tab: 'films', access: ['free']))), isEmpty);
  });

  test('sorting', () {
    expect(ids(applyFilter(films, const FilmFilter(sort: FilmSort.popular))), ['a', 'c', 'b', 'd']);
    expect(ids(applyFilter(films, const FilmFilter(sort: FilmSort.az))), ['b', 'a', 'c', 'd']);
  });

  test('genres offered are the ones the tab uses', () {
    const cats = [Tag(id: 'cat_drama', name: 'Drama'), Tag(id: 'cat_comedy', name: 'Comedy'), Tag(id: 'cat_thriller', name: 'Thriller')];
    final tab = films.where(tabOf('films').contains).toList();
    expect(genresFor(tab, cats).map((t) => t.name), ['Drama', 'Thriller']);
  });

  test('featured: the Studio pick, else the most watched', () {
    expect(featuredIn(films)?.id, 'c');
    expect(featuredIn(films.where((f) => !f.featured).toList())?.id, 'a');
    expect(featuredIn(const []), isNull);
  });

  test('filters compare by value, whatever the order', () {
    expect(const FilmFilter(genres: ['x', 'y']), const FilmFilter(genres: ['y', 'x']));
    expect(const FilmFilter(genres: ['x']).isFiltered, isTrue);
    expect(const FilmFilter(tab: 'films', genres: ['x'], sort: FilmSort.az).cleared(), const FilmFilter(tab: 'films', sort: FilmSort.az));
  });
}
