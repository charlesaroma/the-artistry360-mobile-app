// ─── Home View Model ──────────────────────────────────────────────
// Home is three things joined: the Studio's settings, the catalogue and the
// member's library (for "Continue watching").
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/domain/use_cases/build_home.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/site_viewmodel.dart';

part 'home_viewmodel.g.dart';

/// Hero, rows and community card, ready to draw.
@riverpod
Future<HomeLayout> homeLayout(Ref ref) async {
  final continueIds = ref.watch(myLibraryProvider.select((l) => l.value?.continueIds.join(',') ?? ''));
  final (config, films) = await (ref.watch(siteConfigProvider.future), ref.watch(titlesProvider.future)).wait;
  return HomeLayout.build(config, films, continueIds: continueIds.isEmpty ? const [] : continueIds.split(','));
}
