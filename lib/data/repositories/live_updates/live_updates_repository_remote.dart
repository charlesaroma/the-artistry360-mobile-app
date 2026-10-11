// ─── Live Updates Repository (API) ────────────────────────────────
import 'dart:async';

import 'package:artistry360_stream/data/repositories/live_updates/live_updates_repository.dart';
import 'package:artistry360_stream/data/services/realtime/live_invalidation.dart';

/// The backend's Socket.IO server (docs/17-api-server.md, Realtime).
class LiveUpdatesRepositoryRemote implements LiveUpdatesRepository {
  LiveUpdatesRepositoryRemote({required String origin, required String? Function() token}) {
    _live = LiveInvalidation(
      origin: origin,
      token: token,
      onEntity: _changes.add,
      onReconnect: (roots) => roots.forEach((root) => _changes.add([root])),
    )..start(signedIn: false);
  }

  final _changes = StreamController<List<String>>.broadcast();
  late final LiveInvalidation _live;

  @override
  Stream<List<String>> get changes => _changes.stream;

  @override
  void setSignedIn(bool signedIn) => _live.setSignedIn(signedIn);

  @override
  void dispose() {
    _live.dispose();
    _changes.close();
  }
}
