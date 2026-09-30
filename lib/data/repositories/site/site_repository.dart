// ─── Site Repository ──────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/site_config.dart';

/// The Studio's Home settings: hero, rows and the community card.
abstract interface class SiteRepository {
  Future<SiteConfig> config();
}
