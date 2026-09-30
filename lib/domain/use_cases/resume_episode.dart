// ─── Resume ───────────────────────────────────────────────────────
// Where Play goes for a series: the episode last watched, or the next one
// if it was finished, else the first. Ported from the web's episodes.js.
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/domain/models/library.dart';

class ResumePoint {
  const ResumePoint(this.episode, {required this.resume});
  final Episode episode;

  /// True: "Resume S1:E3". False: "Play S1:E4" (from the start).
  final bool resume;
}

ResumePoint? resumeEpisode(Film film, Library library, DateTime now) {
  final all = playableEpisodes(film, now);
  if (all.isEmpty) return null;
  final ids = {for (final e in all) e.id};
  var lastId = library.progress[film.id]?.episodeId;
  if (lastId == null) {
    final seen = library.episodes.entries.where((e) => ids.contains(e.key)).toList()
      ..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));
    lastId = seen.firstOrNull?.key;
  }
  final last = all.where((e) => e.id == lastId).firstOrNull;
  if (last == null) return ResumePoint(all.first, resume: false);
  if (library.episodes[last.id]?.done ?? false) {
    return ResumePoint(nextEpisode(film, last.id, now) ?? all.first, resume: false);
  }
  return ResumePoint(last, resume: true);
}
