// ─── Playback DTO ─────────────────────────────────────────────────
// `POST streaming/playback` →
//   { url, expiresAt, captions: [{ lang, label, src }], intro?: { start, end }, adBreaks: [0] }
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/playback_grant.dart';

part 'playback_api_model.g.dart';

@JsonSerializable(createToJson: false)
class PlaybackApiModel {
  const PlaybackApiModel({required this.url, required this.expiresAt, this.captions = const [], this.intro, this.adBreaks = const []});
  final String url;
  final DateTime expiresAt;
  final List<GrantCaptionApiModel> captions;
  final GrantIntroApiModel? intro;
  final List<double> adBreaks;

  factory PlaybackApiModel.fromJson(Map<String, dynamic> json) => _$PlaybackApiModelFromJson(json);

  PlaybackGrant toEntity() => PlaybackGrant(
        url: url,
        expiresAt: expiresAt,
        captions: [for (final c in captions) Caption(lang: c.lang, label: c.label, src: c.src)],
        intro: intro?.toEntity(),
        adBreaks: adBreaks,
      );
}

@JsonSerializable(createToJson: false)
class GrantCaptionApiModel {
  const GrantCaptionApiModel({required this.lang, required this.label, required this.src});
  final String lang;
  final String label;
  final String src;

  factory GrantCaptionApiModel.fromJson(Map<String, dynamic> json) => _$GrantCaptionApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class GrantIntroApiModel {
  const GrantIntroApiModel({required this.start, required this.end});
  final double start;
  final double end;

  factory GrantIntroApiModel.fromJson(Map<String, dynamic> json) => _$GrantIntroApiModelFromJson(json);
  Intro? toEntity() => end > start ? Intro(start: start, end: end) : null;
}
