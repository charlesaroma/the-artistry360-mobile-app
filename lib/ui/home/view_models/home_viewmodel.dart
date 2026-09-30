// ─── Home View Model ──────────────────────────────────────────────
// Home is three things joined: the Studio's settings, the catalogue and the
// member's library (for "Continue watching").
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/site_config.dart';
import 'package:artistry360_stream/domain/use_cases/build_home.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/utils/cache_for.dart';

part 'home_viewmodel.g.dart';

/// The Studio's Home settings, kept 10 minutes after Home stops using them.
@riverpod
Future<SiteConfig> siteConfig(Ref ref) {
  ref.cacheFor(const Duration(minutes: 10));
  return ref.watch(siteRepositoryProvider).config();
}

/// Hero, rows and community card, ready to draw.
@riverpod
Future<HomeLayout> homeLayout(Ref ref) async {
  final continueIds = ref.watch(myLibraryProvider.select((l) => l.value?.continueIds.join(',') ?? ''));
  final (config, films) = await (ref.watch(siteConfigProvider.future), ref.watch(titlesProvider.future)).wait;
  return HomeLayout.build(config, films, continueIds: continueIds.isEmpty ? const [] : continueIds.split(','));
}
