// ─── Playback Repository (API) ────────────────────────────────────
import 'package:artistry360_stream/data/model/playback_api_model.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';

/// `POST streaming/playback`: the server checks access and signs the link.
class PlaybackRepositoryRemote implements PlaybackRepository {
  PlaybackRepositoryRemote(this._api);
  final ApiClient _api;

  @override
  Future<PlaybackGrant> start(String titleId, {String? episodeId}) => guard(() async => PlaybackApiModel.fromJson(
        await _api.post<Map<String, dynamic>>('/streaming/playback', body: {'titleId': titleId, 'episodeId': ?episodeId}),
      ).toEntity());
}
