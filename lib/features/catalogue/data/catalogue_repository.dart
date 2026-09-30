import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../core/env/env.dart';
import 'demo_titles.dart';
import 'film.dart';

part 'catalogue_repository.g.dart';

/// The catalogue: published titles only. The only code that calls `streaming/titles`.
abstract class CatalogueRepository {
  Future<List<Film>> titles();
  Future<Film> title(String id);
}

@Riverpod(keepAlive: true)
CatalogueRepository catalogueRepository(Ref ref) =>
    Env.useMocks ? DemoCatalogueRepository() : HttpCatalogueRepository(ref.watch(apiClientProvider));

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<Film>> titles() async {
    final list = await _api.get<List<dynamic>>('/streaming/titles', query: {'published': true});
    return list.map((j) => Film.fromJson(j as Map<String, dynamic>)).toList();
  }

  @override
  Future<Film> title(String id) async => Film.fromJson(await _api.get<Map<String, dynamic>>('/streaming/titles/$id'));
}

/// Demo catalogue until the API is live (a small copy of the stream site's seed).
class DemoCatalogueRepository implements CatalogueRepository {
  @override
  Future<List<Film>> titles() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return demoTitles;
  }

  @override
  Future<Film> title(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return demoTitles.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const ApiError(code: 'not_found', message: "This title isn't available.", status: 404),
    );
  }
}
