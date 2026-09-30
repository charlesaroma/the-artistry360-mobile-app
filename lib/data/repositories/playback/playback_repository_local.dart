// ─── Playback Repository (demo) ───────────────────────────────────
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show rootBundle;

import 'package:artistry360_stream/data/model/playback_api_model.dart';
import 'package:artistry360_stream/data/model/title_api_model.dart';
import 'package:artistry360_stream/data/repositories/playback/playback_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';
import 'package:artistry360_stream/domain/use_cases/check_access.dart';

/// Plays the demo streams in titles.json, applying the server's access rule
/// ([canWatch]) so locked titles really are locked in the demo.
class PlaybackRepositoryLocal implements PlaybackRepository {
  PlaybackRepositoryLocal(this._currentMember);
  final Member? Function() _currentMember;

  @override
  Future<PlaybackGrant> start(String titleId, {String? episodeId, bool dataSaver = false}) async {
    final member = _currentMember() ?? (throw const Unauthorized());
    await demoLatency(400);
    final raw = (await loadDemoJson('titles') as List).cast<Map<String, dynamic>>().where((t) => t['id'] == titleId).firstOrNull;
    if (raw == null) throw const NotFound("This title isn't available.");
    final film = TitleApiModel.fromJson(raw).toEntity();
    if (!canWatch(film, member)) throw const Locked();

    // ── Which stream ──
    var url = raw['playbackUrl'] as String?;
    Intro? intro;
    if (episodeId != null) {
      final episodes = [
        for (final s in (raw['seasons'] as List? ?? const []).cast<Map<String, dynamic>>()) ...(s['episodes'] as List).cast<Map<String, dynamic>>(),
      ];
      final ep = episodes.where((e) => e['id'] == episodeId).firstOrNull ?? (throw const NotFound("That episode isn't available."));
      url = ep['playbackUrl'] as String?;
      intro = ep['intro'] == null ? null : GrantIntroApiModel.fromJson(ep['intro'] as Map<String, dynamic>).toEntity();
    }
    if (url == null || url.isEmpty) throw const NotFound("This video isn't ready yet.");

    return PlaybackGrant(
      url: url,
      expiresAt: DateTime.now().add(const Duration(hours: 4)),
      captions: film.captions,
      intro: intro,
      adBreaks: film.access == AccessTier.free ? const [0] : const [],
    );
  }

  /// The demo's bundled files, in `assets/demo/captions/`.
  @override
  Future<String> captionText(Caption caption) async {
    final name = Uri.parse(caption.src).pathSegments.lastOrNull ?? '';
    try {
      return await rootBundle.loadString('assets/demo/captions/$name');
    } on FlutterError {
      throw const NotFound("Subtitles aren't available.");
    }
  }
}
