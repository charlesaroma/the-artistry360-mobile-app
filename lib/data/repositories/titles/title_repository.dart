// ─── Title Repository ─────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';

/// The catalogue: published titles only. Implemented by
/// `TitleRepositoryRemote` (the API) and `TitleRepositoryLocal` (demo data);
/// config/dependencies.dart picks one. Errors leave as domain `Failure`s.
abstract interface class TitleRepository {
  Future<List<Film>> titles();
  Future<Film> title(String id);

  /// Types and categories, for filters, chips and labels.
  Future<Taxonomy> taxonomy();
}
