// ─── Legal View Model ─────────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/legal_doc.dart';
import 'package:artistry360_stream/utils/cache_for.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'legal_viewmodel.g.dart';

@riverpod
Future<LegalDoc> legalDoc(Ref ref, String slug) {
  ref.cacheFor(const Duration(hours: 1));
  ref.watch(liveRevisionProvider(LiveEntity.legal));
  return ref.watch(contentRepositoryProvider).legal(slug);
}
