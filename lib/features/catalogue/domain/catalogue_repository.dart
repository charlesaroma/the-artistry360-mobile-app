import 'film.dart';

/// The catalogue: published titles only (a port: implemented in `data/`,
/// bound in `app/di.dart`). Failures are domain `Failure`s.
abstract interface class CatalogueRepository {
  Future<List<Film>> titles();
  Future<Film> title(String id);
}
