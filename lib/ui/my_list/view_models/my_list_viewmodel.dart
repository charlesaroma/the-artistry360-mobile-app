// ─── My List View Model ───────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';

part 'my_list_viewmodel.g.dart';

class MyListView {
  const MyListView({required this.continueWatching, required this.saved});
  final List<Film> continueWatching;
  final List<Film> saved;

  bool get isEmpty => continueWatching.isEmpty && saved.isEmpty;
}

/// Continue watching and Saved, as titles, in the library's order.
@riverpod
Future<MyListView> myListView(Ref ref) async {
  final (films, library) = await (ref.watch(titlesProvider.future), ref.watch(myLibraryProvider.future)).wait;
  final byId = {for (final f in films) f.id: f};
  return MyListView(
    continueWatching: [for (final id in library.continueIds) ?byId[id]],
    saved: [for (final id in library.watchlist) ?byId[id]],
  );
}
