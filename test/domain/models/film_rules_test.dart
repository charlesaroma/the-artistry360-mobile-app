import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';

import '../../../testing/models/films.dart';

void main() {
  final now = DateTime(2026, 9, 30);

  group('likedPercent', () {
    test('love and like count as liked', () => expect(likedPercent(const Ratings(love: 410, like: 220, meh: 18)), 97));
    test('under 20 ratings says nothing', () => expect(likedPercent(const Ratings(love: 10, like: 5, meh: 4)), isNull));
    test('no ratings says nothing', () => expect(likedPercent(null), isNull));
  });

  test('formatDuration', () {
    expect(formatDuration(5580), '1:33:00');
    expect(formatDuration(1620), '27:00');
    expect(formatDuration(0), '');
  });

  group('episodes', () {
    final s = series();

    test('seasons in order, episodes sorted, scheduled ones still listed', () {
      final seasons = listedSeasons(s);
      expect(seasons.map((x) => x.number), [1, 2]);
      expect(seasons.last.episodes.map((e) => e.id), ['s2e1', 's2e2']);
    });

    test('only released episodes play, across seasons in order', () {
      expect(playableEpisodes(s, now).map((e) => e.id), ['s1e1', 's1e2', 's1e3', 's2e1']);
      expect(isReleased(episodeById(s, 's2e2')!, now), isFalse);
    });

    test('next episode crosses into the next season; none after the last one out', () {
      expect(nextEpisode(s, 's1e3', now)?.id, 's2e1');
      expect(nextEpisode(s, 's2e1', now), isNull);
    });

    test('labels', () => expect(episodeById(s, 's1e2')!.label, 'S1:E2'));
  });

  group('age ratings', () {
    test('meaning', () => expect(ratingMeaning('PG')?.$1, 'Parental guidance'));
    test('unknown rating has no meaning', () => expect(ratingMeaning('X'), isNull));
    test('advisory line reads as a sentence', () {
      expect(advisoryLine(['Violence', 'Language', 'Alcohol']), 'Violence, language and alcohol');
      expect(advisoryLine(['Language']), 'Language');
      expect(advisoryLine([]), '');
    });
  });
}
