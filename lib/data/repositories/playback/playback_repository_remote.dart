// ─── Playback Repository (API) ────────────────────────────────────
import 'package:dio/dio.dart';

import 'package:artistry360_stream/data/model/playback_api_model.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';

/// `POST streaming/playback`: the server checks access and signs the link.
class PlaybackRepositoryRemote implements PlaybackRepository {
  PlaybackRepositoryRemote(this._api, {required this.siteBase, Dio? files}) : _files = files ?? Dio();
  final ApiClient _api;

  /// Where site-relative caption paths live (`/captions/…`).
  final String siteBase;

  /// A plain client for caption files: never sends the member's token to a
  /// file host.
  final Dio _files;

  @override
  Future<PlaybackGrant> start(String titleId, {String? episodeId, bool dataSaver = false}) => guard(() async => PlaybackApiModel.fromJson(
        await _api.post<Map<String, dynamic>>('/streaming/playback', body: {
          'titleId': titleId,
          'episodeId': ?episodeId,
          if (dataSaver) 'quality': 'data_saver',
        }),
      ).toEntity());

  @override
  Future<String> captionText(Caption caption) async {
    final uri = Uri.parse(siteBase).resolve(caption.src);
    if (uri.scheme != 'https') throw const NotFound("Subtitles aren't available.");
    try {
      final res = await _files.getUri<String>(uri, options: Options(responseType: ResponseType.plain, receiveTimeout: const Duration(seconds: 15)));
      return res.data ?? '';
    } on DioException {
      throw const Offline("Subtitles didn't load.");
    }
  }
}
