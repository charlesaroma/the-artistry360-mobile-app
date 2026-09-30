// ─── Legal View Model ─────────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/legal_doc.dart';
import 'package:artistry360_stream/utils/cache_for.dart';

part 'legal_viewmodel.g.dart';

@riverpod
Future<LegalDoc> legalDoc(Ref ref, String slug) {
  ref.cacheFor(const Duration(hours: 1));
  return ref.watch(contentRepositoryProvider).legal(slug);
}
