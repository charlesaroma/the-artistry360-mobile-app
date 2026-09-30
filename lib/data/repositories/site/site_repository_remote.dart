// ─── Site Repository (API) ────────────────────────────────────────
import 'package:artistry360_stream/data/model/site_api_model.dart';
import 'package:artistry360_stream/data/repositories/site/site_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';

/// `GET stream/site`.
class SiteRepositoryRemote implements SiteRepository {
  SiteRepositoryRemote(this._api);
  final ApiClient _api;

  @override
  Future<SiteConfig> config() => guard(() async => SiteApiModel.fromJson(await _api.get<Map<String, dynamic>>('/stream/site')).toEntity());
}
