// ─── Catalogue View Model ─────────────────────────────────────────
// The catalogue, shared by Home, Films, Search and the title page.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';
import 'package:artistry360_stream/utils/cache_for.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'catalogue_viewmodel.g.dart';

/// Every published title. Kept 10 minutes after the last screen stops using
/// it, so going back is instant (the web's `staleTime`/`gcTime`).
@riverpod
Future<List<Film>> titles(Ref ref) {
  ref.cacheFor(const Duration(minutes: 10));
  ref.watch(liveRevisionProvider(LiveEntity.titles));
  return ref.watch(titleRepositoryProvider).titles();
}

/// Types and categories, for filters and labels. They rarely change.
@riverpod
Future<Taxonomy> taxonomy(Ref ref) {
  ref.cacheFor(const Duration(minutes: 30));
  ref.watch(liveRevisionProvider(LiveEntity.taxonomy));
  return ref.watch(titleRepositoryProvider).taxonomy();
}
