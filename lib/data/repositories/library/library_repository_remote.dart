// ─── Library (API) ────────────────────────────────────────────────
import 'package:artistry360_stream/data/model/library_api_model.dart';
import 'package:artistry360_stream/data/repositories/library/library_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/domain/models/library.dart';

/// `GET library` and the writes under `library/` (docs/04-backend-readiness.md).
/// The server knows the member from the access token; no ids in the path.
class LibraryRepositoryRemote implements LibraryRepository {
  LibraryRepositoryRemote(this._api);
  final ApiClient _api;

  static String _id(String id) => Uri.encodeComponent(id);

  @override
  Future<Library> load() => guard(() async => LibraryApiModel.fromJson(await _api.get<Map<String, dynamic>>('/library')).toEntity());

  @override
  Future<void> addToList(String titleId) => guard(() => _api.put<dynamic>('/library/watchlist/${_id(titleId)}'));

  @override
  Future<void> removeFromList(String titleId) => guard(() => _api.delete<dynamic>('/library/watchlist/${_id(titleId)}'));

  @override
  Future<void> rate(String titleId, Rating? rating) => guard(() => rating == null
      ? _api.delete<dynamic>('/library/ratings/${_id(titleId)}')
      : _api.put<dynamic>('/library/ratings/${_id(titleId)}', body: {'rating': rating.name}));

  @override
  Future<void> saveProgress({required String titleId, String? episodeId, required double seconds, required double duration, bool done = false}) =>
      guard(() => _api.put<dynamic>('/library/progress', body: {
            'titleId': titleId,
            'episodeId': ?episodeId,
            'seconds': seconds,
            'duration': duration,
            'done': done,
          }));

  @override
  Future<void> removeProgress(String titleId) => guard(() => _api.delete<dynamic>('/library/progress/${_id(titleId)}'));

  @override
  Future<void> clearProgress() => guard(() => _api.delete<dynamic>('/library/progress'));
}
