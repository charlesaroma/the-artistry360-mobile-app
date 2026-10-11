// ─── Library View Model ───────────────────────────────────────────
// The member's library as one piece of state. Writes are optimistic: the
// screen changes at once, the port is called, and a failure puts it back.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'library_viewmodel.g.dart';

@Riverpod(keepAlive: true)
class MyLibrary extends _$MyLibrary {
  LibraryRepository get _repo => ref.read(libraryRepositoryProvider);

  /// Reloads whenever the signed-in member changes; empty when signed out,
  /// so nothing of one member's library is ever shown to the next.
  @override
  Future<Library> build() async {
    final memberId = ref.watch(sessionProvider.select((s) => s.value?.id));
    if (memberId == null) return Library.empty;
    // Changed elsewhere (the website, another phone): reload.
    ref.watch(liveRevisionProvider(LiveEntity.member));
    return ref.watch(libraryRepositoryProvider).load();
  }

  Library get _now => state.value ?? Library.empty;

  /// Shows [next] now, runs [write], and restores the old state if it fails.
  Future<void> _optimistic(Library next, Future<void> Function() write) async {
    final before = _now;
    state = AsyncData(next);
    try {
      await write();
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }

  // ── My List ──

  /// Adds or removes; returns whether the title is now on the list.
  Future<bool> toggleList(String titleId) async {
    final l = _now;
    final adding = !l.onList(titleId);
    await _optimistic(
      l.copyWith(watchlist: adding ? [titleId, ...l.watchlist] : [...l.watchlist.where((id) => id != titleId)]),
      () => adding ? _repo.addToList(titleId) : _repo.removeFromList(titleId),
    );
    return adding;
  }

  // ── Ratings ──

  /// Tapping the current rating again clears it.
  Future<void> rate(String titleId, Rating rating) {
    final l = _now;
    final next = l.ratings[titleId] == rating ? null : rating;
    final ratings = {...l.ratings}..remove(titleId);
    return _optimistic(
      l.copyWith(ratings: next == null ? ratings : {...ratings, titleId: next}),
      () => _repo.rate(titleId, next),
    );
  }

  // ── Progress ──

  /// From the player. Not optimistic-with-rollback: a missed save is
  /// harmless, the next one (5 s later) catches up.
  Future<void> saveProgress({required String titleId, String? episodeId, required double seconds, required double duration, bool done = false}) async {
    final at = DateTime.now();
    final l = _now;
    state = AsyncData(l.copyWith(
      progress: {...l.progress, titleId: Progress(seconds: seconds, duration: duration, updatedAt: at, episodeId: episodeId, done: done && episodeId == null)},
      episodes: episodeId == null ? null : {...l.episodes, episodeId: Progress(seconds: seconds, duration: duration, updatedAt: at, done: done)},
    ));
    await _repo.saveProgress(titleId: titleId, episodeId: episodeId, seconds: seconds, duration: duration, done: done);
  }

  Future<void> removeProgress(String titleId) {
    final l = _now;
    return _optimistic(l.copyWith(progress: {...l.progress}..remove(titleId)), () => _repo.removeProgress(titleId));
  }

  Future<void> clearProgress() => _optimistic(_now.copyWith(progress: const {}, episodes: const {}), _repo.clearProgress);
}
