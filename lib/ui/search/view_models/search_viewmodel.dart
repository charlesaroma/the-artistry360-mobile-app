// ─── Search View Model ────────────────────────────────────────────
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/use_cases/search_titles.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

part 'search_viewmodel.g.dart';

/// Search results for [query]; each query is its own cached entry.
@riverpod
Future<List<Film>> searchResults(Ref ref, String query) async => searchFilms(await ref.watch(titlesProvider.future), query);

/// The member's recent searches, newest first. Empty when signed out, and
/// reloaded for whoever signs in next.
@riverpod
class RecentSearches extends _$RecentSearches {
  String? get _member => ref.read(sessionProvider).value?.id;

  @override
  Future<List<String>> build() async {
    final id = ref.watch(sessionProvider.select((s) => s.value?.id));
    return id == null ? const [] : ref.watch(searchHistoryRepositoryProvider).recent(id);
  }

  Future<void> _then(Future<void> Function(String id) change) async {
    final id = _member;
    if (id == null) return;
    await change(id);
    // The screen may have closed meanwhile; nothing to refresh then.
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Remembered when the member opens a result, not on every keystroke.
  Future<void> remember(String query) => _then((id) => ref.read(searchHistoryRepositoryProvider).add(id, query));
  Future<void> forget(String query) => _then((id) => ref.read(searchHistoryRepositoryProvider).remove(id, query));
  Future<void> clear() => _then((id) => ref.read(searchHistoryRepositoryProvider).clear(id));
}
