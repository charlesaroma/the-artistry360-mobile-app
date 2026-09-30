// ─── Library DTO ──────────────────────────────────────────────────
// `GET library` as the API sends it; the demo stores the same JSON.
//
//   { "watchlist": ["ttl_001"],
//     "progress": { "titles": { "ttl_020": { "seconds": 310, "duration": 1620,
//                     "episodeId": "cl_s1e2", "updatedAt": "…" } },
//                   "episodes": { "cl_s1e2": { … , "done": false } } },
//     "ratings": { "ttl_001": "love" } }
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/library.dart';

part 'library_api_model.g.dart';

@JsonSerializable()
class LibraryApiModel {
  const LibraryApiModel({this.watchlist = const [], this.progress = const ProgressBookApiModel(), this.ratings = const {}});
  final List<String> watchlist;
  final ProgressBookApiModel progress;

  /// `love`, `like` or `meh`; anything else is ignored.
  final Map<String, String> ratings;

  factory LibraryApiModel.fromJson(Map<String, dynamic> json) => _$LibraryApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$LibraryApiModelToJson(this);

  Library toEntity() => Library(
        watchlist: watchlist,
        progress: progress.titles.map((k, v) => MapEntry(k, v.toEntity())),
        episodes: progress.episodes.map((k, v) => MapEntry(k, v.toEntity())),
        ratings: {
          for (final e in ratings.entries)
            if (Rating.values.asNameMap().containsKey(e.value)) e.key: Rating.values.byName(e.value),
        },
      );

  factory LibraryApiModel.fromEntity(Library l) => LibraryApiModel(
        watchlist: l.watchlist,
        progress: ProgressBookApiModel(
          titles: l.progress.map((k, v) => MapEntry(k, ProgressApiModel.fromEntity(v))),
          episodes: l.episodes.map((k, v) => MapEntry(k, ProgressApiModel.fromEntity(v))),
        ),
        ratings: l.ratings.map((k, v) => MapEntry(k, v.name)),
      );
}

@JsonSerializable()
class ProgressBookApiModel {
  const ProgressBookApiModel({this.titles = const {}, this.episodes = const {}});
  final Map<String, ProgressApiModel> titles;
  final Map<String, ProgressApiModel> episodes;

  factory ProgressBookApiModel.fromJson(Map<String, dynamic> json) => _$ProgressBookApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProgressBookApiModelToJson(this);
}

@JsonSerializable(includeIfNull: false)
class ProgressApiModel {
  const ProgressApiModel({required this.seconds, required this.duration, required this.updatedAt, this.episodeId, this.done = false});
  final double seconds;
  final double duration;
  final DateTime updatedAt;
  final String? episodeId;
  final bool done;

  factory ProgressApiModel.fromJson(Map<String, dynamic> json) => _$ProgressApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProgressApiModelToJson(this);

  Progress toEntity() => Progress(seconds: seconds, duration: duration, updatedAt: updatedAt, episodeId: episodeId, done: done);

  factory ProgressApiModel.fromEntity(Progress p) =>
      ProgressApiModel(seconds: p.seconds, duration: p.duration, updatedAt: p.updatedAt, episodeId: p.episodeId, done: p.done);
}
