// ─── Search View Model ────────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/use_cases/search_titles.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';

part 'search_viewmodel.g.dart';

/// Search results for [query]; each query is its own cached entry.
@riverpod
Future<List<Film>> searchResults(Ref ref, String query) async => searchFilms(await ref.watch(titlesProvider.future), query);
