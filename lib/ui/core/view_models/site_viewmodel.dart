// ─── Site View Model ──────────────────────────────────────────────
// The Studio's site settings, shared by Home and the title page.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';
import 'package:artistry360_stream/utils/cache_for.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'site_viewmodel.g.dart';

/// The Studio's Home settings, kept 10 minutes after Home stops using them.
@riverpod
Future<SiteConfig> siteConfig(Ref ref) {
  ref.cacheFor(const Duration(minutes: 10));
  ref.watch(liveRevisionProvider(LiveEntity.site));
  return ref.watch(siteRepositoryProvider).config();
}
