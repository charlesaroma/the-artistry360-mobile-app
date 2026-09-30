import '../../../core/api/failure_mapping.dart';
import '../domain/catalogue_repository.dart';
import '../domain/film.dart';
import 'catalogue_sources.dart';

/// The catalogue port, over a source (API or demo): DTOs become [Film]s and
/// HTTP errors become domain failures.
class CatalogueRepositoryImpl implements CatalogueRepository {
  CatalogueRepositoryImpl(this._source);
  final CatalogueSource _source;

  @override
  Future<List<Film>> titles() => guard(() async => (await _source.titles()).map((d) => d.toEntity()).toList());

  @override
  Future<Film> title(String id) => guard(() async => (await _source.title(id)).toEntity());
}
