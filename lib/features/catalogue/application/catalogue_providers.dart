import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/cache/cache_for.dart';
import '../domain/browse.dart';
import '../domain/catalogue_repository.dart';
import '../domain/film.dart';

part 'catalogue_providers.g.dart';

/// The catalogue port. Declared here, bound in `app/di.dart` (demo or HTTP),
/// and overridden with fakes in tests.
@Riverpod(keepAlive: true)
CatalogueRepository catalogueRepository(Ref ref) => throw UnimplementedError('Bound in app/di.dart');

/// Every published title. Kept 10 minutes after the last screen stops using
/// it, so going back is instant (the web's `staleTime`/`gcTime`).
@riverpod
Future<List<Film>> titles(Ref ref) {
  ref.cacheFor(const Duration(minutes: 10));
  return ref.watch(catalogueRepositoryProvider).titles();
}

/// Home's hero and rows, derived from the catalogue (no extra request).
@riverpod
Future<HomeLayout> homeLayout(Ref ref) async => HomeLayout.from(await ref.watch(titlesProvider.future));

/// Search results for [query]; each query is its own cached entry.
@riverpod
Future<List<Film>> searchResults(Ref ref, String query) async => searchFilms(await ref.watch(titlesProvider.future), query);

/// One title; the id is its cache key, like `["site", "title", id]` on the web.
@riverpod
Future<Film> title(Ref ref, String id) {
  ref.cacheFor(const Duration(minutes: 5));
  return ref.watch(catalogueRepositoryProvider).title(id);
}
