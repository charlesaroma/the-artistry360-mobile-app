// ─── Library Port ─────────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/library.dart';

/// The signed-in member's library (docs/04-backend-readiness.md). Bound in
/// config/dependencies.dart per member. Each write returns nothing: screens update
/// optimistically and reload on failure.
abstract interface class LibraryRepository {
  Future<Library> load();

  Future<void> addToList(String titleId);
  Future<void> removeFromList(String titleId);

  /// Null clears the rating.
  Future<void> rate(String titleId, Rating? rating);

  /// From the player every 5 s, and on pause and exit.
  Future<void> saveProgress({required String titleId, String? episodeId, required double seconds, required double duration, bool done = false});

  /// Viewing activity: forget one title, or everything.
  Future<void> removeProgress(String titleId);
  Future<void> clearProgress();
}
