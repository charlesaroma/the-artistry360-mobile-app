import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/use_cases/search_titles.dart';

Film f(String id, String title, {String type = 'film', int? year, AccessTier access = AccessTier.subscription, bool series = false, String backdrop = '', String synopsis = ''}) =>
    Film(id: id, title: title, type: type, synopsis: synopsis, poster: 'p', backdrop: backdrop, releaseYear: year, access: access, isSeries: series);

void main() {
  final catalogue = [
    f('1', 'Kings & Queens', year: 2025, backdrop: 'b1'),
    f('2', 'Monologue Masterclass', type: 'class', year: 2026, access: AccessTier.free),
    f('3', 'Campus Lights', type: 'series', year: 2026, series: true, backdrop: 'b3'),
    f('4', 'Boda Nights', year: 2024, synopsis: 'A rider crosses Kampala after midnight.'),
  ];

  group('searchFilms', () {
    test('title matches beat story matches; case does not matter', () {
      final r = searchFilms(catalogue, 'KAMPALA');
      expect(r.map((x) => x.id), ['4']);
      expect(searchFilms(catalogue, 'kings').single.id, '1');
    });

    test('a title starting with the query ranks first', () {
      final r = searchFilms([f('a', 'The Campus'), f('b', 'Campus Lights')], 'campus');
      expect(r.map((x) => x.id), ['b', 'a']);
    });

    test('accents and blank queries', () {
      expect(searchFilms([f('x', 'Café Stories')], 'cafe').single.id, 'x');
      expect(searchFilms(catalogue, '   '), isEmpty);
    });
  });
}
