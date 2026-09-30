import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';
import 'package:artistry360_stream/domain/use_cases/build_home.dart';

import '../../../testing/models/films.dart';

void main() {
  final films = [
    film('a', views: 5, releaseAt: DateTime(2026, 1), access: AccessTier.free, categoryIds: ['cat_drama']),
    film('b', views: 50, releaseAt: DateTime(2026, 6), type: 'class', featured: true),
    film('c', views: 20, releaseAt: DateTime(2025, 3), access: AccessTier.payPerView),
  ];
  List<String> ids(List<Film> f) => [for (final x in f) x.id];

  group('resolveRow', () {
    test('trending: most viewed first', () => expect(ids(resolveRow('trending', films)), ['b', 'c', 'a']));
    test('new: latest release first', () => expect(ids(resolveRow('new', films)), ['b', 'a', 'c']));
    test('continue: in the library order, unknown ids skipped', () {
      expect(ids(resolveRow('continue', films, continueIds: ['c', 'gone', 'a'])), ['c', 'a']);
    });
    test('tier, type and category', () {
      expect(ids(resolveRow('tier:free', films)), ['a']);
      expect(ids(resolveRow('tier:ppv', films)), ['c']);
      expect(ids(resolveRow('type:class', films)), ['b']);
      expect(ids(resolveRow('category:cat_drama', films)), ['a']);
    });
    test('unknown sources are empty, not errors', () {
      expect(resolveRow('mystery', films), isEmpty);
      expect(resolveRow('mystery:x', films), isEmpty);
    });
  });

  group('HomeLayout.build', () {
    SiteConfig config({List<String> hero = const []}) => SiteConfig(
          heroIds: hero,
          rows: const [
            RowSpec(id: 'trending', label: 'Most Watched', source: 'trending'),
            RowSpec(id: 'continue', label: 'Continue Watching', source: 'continue'),
            RowSpec(id: 'shorts', label: 'Shorts', source: 'type:short'),
          ],
          community: const Community(enabled: false),
        );

    test('hero follows the Studio order and skips missing titles', () {
      expect(ids(HomeLayout.build(config(hero: ['c', 'x', 'a']), films).hero), ['c', 'a']);
    });

    test('no hero set: featured titles lead', () => expect(ids(HomeLayout.build(config(), films).hero), ['b']));

    test('empty rows are left out; badges and progress by source', () {
      final home = HomeLayout.build(config(), films, continueIds: ['a']);
      expect(home.rows.map((r) => r.label), ['Most Watched', 'Continue Watching']);
      expect(home.rows.first.ranked, isTrue);
      expect(home.rows.last.showsProgress, isTrue);
    });
  });
}
