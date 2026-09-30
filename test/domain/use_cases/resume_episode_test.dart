import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/domain/use_cases/resume_episode.dart';

import '../../../testing/models/films.dart';

void main() {
  final now = DateTime(2026, 9, 30);
  final s = series();
  Progress p({String? ep, bool done = false, int minute = 0}) =>
      Progress(seconds: 300, duration: 1600, updatedAt: DateTime(2026, 9, 29, 20, minute), episodeId: ep, done: done);

  test('never watched: the first episode, from the start', () {
    final r = resumeEpisode(s, Library.empty, now)!;
    expect((r.episode.id, r.resume), ('s1e1', false));
  });

  test('part-watched: resume that episode', () {
    final r = resumeEpisode(s, Library(progress: {s.id: p(ep: 's1e2')}), now)!;
    expect((r.episode.id, r.resume), ('s1e2', true));
  });

  test('finished: the next one, even across seasons', () {
    final r = resumeEpisode(s, Library(progress: {s.id: p(ep: 's1e3')}, episodes: {'s1e3': p(done: true)}), now)!;
    expect((r.episode.id, r.resume), ('s2e1', false));
  });

  test('finished the last one out: back to the start', () {
    final r = resumeEpisode(s, Library(progress: {s.id: p(ep: 's2e1')}, episodes: {'s2e1': p(done: true)}), now)!;
    expect(r.episode.id, 's1e1');
  });

  test('no title entry: the latest episode watched decides', () {
    final lib = Library(episodes: {'s1e1': p(minute: 1), 's1e2': p(minute: 9)});
    expect(resumeEpisode(s, lib, now)!.episode.id, 's1e2');
  });

  test('a film has no episodes', () => expect(resumeEpisode(film('f'), Library.empty, now), isNull));
}
