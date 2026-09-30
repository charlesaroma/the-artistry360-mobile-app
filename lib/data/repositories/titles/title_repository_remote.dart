// ─── Title Repository (API) ───────────────────────────────────────
import 'package:artistry360_stream/data/model/title_api_model.dart';
import 'package:artistry360_stream/data/repositories/titles/title_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';

/// `GET streaming/titles` (published only), `streaming/titles/:id`,
/// `streaming/types` and `streaming/categories`.
class TitleRepositoryRemote implements TitleRepository {
  TitleRepositoryRemote(this._api);
  final ApiClient _api;

  static List<T> _list<T>(List<dynamic> json, T Function(Map<String, dynamic>) parse) => [for (final j in json) parse(j as Map<String, dynamic>)];

  @override
  Future<List<Film>> titles() => guard(() async => [
        for (final t in _list(await _api.get<List<dynamic>>('/streaming/titles', query: {'published': true}), TitleApiModel.fromJson)) t.toEntity(),
      ]);

  @override
  Future<Film> title(String id) =>
      guard(() async => TitleApiModel.fromJson(await _api.get<Map<String, dynamic>>('/streaming/titles/${Uri.encodeComponent(id)}')).toEntity());

  @override
  Future<Taxonomy> taxonomy() => guard(() async {
        final (types, categories) = (
          await _api.get<List<dynamic>>('/streaming/types'),
          await _api.get<List<dynamic>>('/streaming/categories'),
        );
        return Taxonomy(
          types: [for (final t in _list(types, TagApiModel.fromJson)) t.toEntity()],
          categories: [for (final c in _list(categories, TagApiModel.fromJson)) c.toEntity()],
        );
      });
}
