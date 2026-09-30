import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/cache/cache_for.dart';
import '../data/catalogue_repository.dart';
import '../data/film.dart';

part 'catalogue_providers.g.dart';

/// Every published title. Kept 10 minutes after the last screen stops using
/// it, so going back is instant (the web's `staleTime`/`gcTime`).
@riverpod
Future<List<Film>> titles(Ref ref) {
  ref.cacheFor(const Duration(minutes: 10));
  return ref.watch(catalogueRepositoryProvider).titles();
}

/// One title; the id is its cache key, like `["site", "title", id]` on the web.
@riverpod
Future<Film> title(Ref ref, String id) {
  ref.cacheFor(const Duration(minutes: 5));
  return ref.watch(catalogueRepositoryProvider).title(id);
}
