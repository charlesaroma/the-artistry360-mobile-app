// ─── Live Updates Repository (demo) ───────────────────────────────
import 'package:artistry360_stream/data/repositories/live_updates/live_updates_repository.dart';

/// The demo has no server, so nothing ever changes elsewhere.
class LiveUpdatesRepositoryLocal implements LiveUpdatesRepository {
  const LiveUpdatesRepositoryLocal();

  @override
  Stream<List<String>> get changes => const Stream.empty();

  @override
  void setSignedIn(bool signedIn) {}

  @override
  void dispose() {}
}
