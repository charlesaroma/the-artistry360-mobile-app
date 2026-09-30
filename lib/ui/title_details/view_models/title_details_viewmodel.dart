// ─── Title Details View Model ─────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/utils/cache_for.dart';

part 'title_details_viewmodel.g.dart';

/// One title; the id is its cache key, like `["site", "title", id]` on the web.
@riverpod
Future<Film> title(Ref ref, String id) {
  ref.cacheFor(const Duration(minutes: 5));
  return ref.watch(titleRepositoryProvider).title(id);
}
