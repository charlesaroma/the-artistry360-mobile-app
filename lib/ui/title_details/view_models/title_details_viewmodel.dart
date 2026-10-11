// ─── Title Details View Model ─────────────────────────────────────
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/use_cases/check_access.dart';
import 'package:artistry360_stream/domain/use_cases/more_like_this.dart';
import 'package:artistry360_stream/domain/use_cases/resume_episode.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/utils/cache_for.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'title_details_viewmodel.g.dart';

/// One title; the id is its cache key, like `["site", "title", id]` on the web.
@riverpod
Future<Film> title(Ref ref, String id) {
  ref.cacheFor(const Duration(minutes: 5));
  ref.watch(liveRevisionProvider(LiveEntity.titles));
  return ref.watch(titleRepositoryProvider).title(id);
}

/// Titles like this one, from the catalogue.
@riverpod
Future<List<Film>> similarTitles(Ref ref, String id) async {
  final (film, all) = await (ref.watch(titleProvider(id).future), ref.watch(titlesProvider.future)).wait;
  return moreLikeThis(film, all);
}

/// What the big button does: play, resume, continue an episode, or say the
/// title is locked. Kept here so the rule is in one place, not in `build()`.
class PlayAction {
  const PlayAction({required this.label, required this.allowed, this.episodeId, this.resumes = false});

  /// "Play", "Resume", "Play S1:E1" or "Continue S1:E3".
  final String label;

  /// A hint only: the server checks again when playback starts.
  final bool allowed;
  final String? episodeId;

  /// There is a saved place to pick up from, so "Start over" makes sense.
  final bool resumes;
}

@riverpod
PlayAction playAction(Ref ref, Film film) {
  final member = ref.watch(sessionProvider).value;
  final allowed = canWatch(film, member);
  if (film.isSeries) {
    final library = ref.watch(myLibraryProvider).value;
    final next = library == null ? null : resumeEpisode(film, library, DateTime.now());
    if (next == null) return PlayAction(label: 'Play', allowed: allowed);
    return PlayAction(label: '${next.resume ? 'Continue' : 'Play'} ${next.episode.label}', allowed: allowed, episodeId: next.episode.id, resumes: next.resume);
  }
  final started = ref.watch(myLibraryProvider.select((l) => l.value?.progress[film.id]?.isUnfinished ?? false));
  return PlayAction(label: started ? 'Resume' : 'Play', allowed: allowed, resumes: started);
}
