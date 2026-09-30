// ─── Content Repository ───────────────────────────────────────────
import 'package:artistry360_stream/domain/models/legal_doc.dart';

/// Pages of text the Studio publishes: the legal pages, shown in the app
/// from the same source as the website.
abstract interface class ContentRepository {
  /// `terms`, `privacy`, `refunds`, `community`, `cookies`, `copyright`.
  Future<LegalDoc> legal(String slug);
}
