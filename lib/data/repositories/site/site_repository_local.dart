// ─── Site Repository (demo) ───────────────────────────────────────
import 'package:artistry360_stream/data/model/site_api_model.dart';
import 'package:artistry360_stream/data/repositories/site/site_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';

/// assets/demo/site.json.
class SiteRepositoryLocal implements SiteRepository {
  @override
  Future<SiteConfig> config() async => SiteApiModel.fromJson(await loadDemoJson('site') as Map<String, dynamic>).toEntity();
}
