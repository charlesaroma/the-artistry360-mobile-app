// ─── Title Repository (demo) ──────────────────────────────────────
import 'package:artistry360_stream/data/model/title_api_model.dart';
import 'package:artistry360_stream/data/repositories/titles/title_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';

/// assets/demo/titles.json, types.json and categories.json: the API's own
/// JSON, parsed by the same API models. Like the API, only published titles.
class TitleRepositoryLocal implements TitleRepository {
  Future<List<Film>> _published() async => [
        for (final j in (await loadDemoJson('titles') as List).cast<Map<String, dynamic>>())
          if (j['publishStatus'] == null || j['publishStatus'] == 'published') TitleApiModel.fromJson(j).toEntity(),
      ];

  @override
  Future<List<Film>> titles() async {
    await demoLatency();
    return _published();
  }

  @override
  Future<Film> title(String id) async {
    await demoLatency(200);
    return (await _published()).where((t) => t.id == id).firstOrNull ?? (throw const NotFound("This title isn't available."));
  }

  @override
  Future<Taxonomy> taxonomy() async {
    List<Tag> tags(dynamic json) => [for (final j in json as List) TagApiModel.fromJson(j as Map<String, dynamic>).toEntity()];
    return Taxonomy(types: tags(await loadDemoJson('types')), categories: tags(await loadDemoJson('categories')));
  }
}
