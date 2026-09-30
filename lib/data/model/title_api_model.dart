// ─── Film DTO ─────────────────────────────────────────────────────
// A title exactly as `GET streaming/titles` sends it (and as the demo JSON in
// assets/demo/titles.json holds it). Only this file knows the wire format;
// `toEntity()` turns it into the domain's [Film].
//
// Deliberately NOT read: `playbackUrl` and `access.priceUGX`. Stream links
// come only from the playback port (a short-lived grant), and the app never
// shows prices (docs/01-app-plan.md, store rules).
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/taxonomy.dart';

part 'title_api_model.g.dart';

@JsonSerializable(createToJson: false)
class TitleApiModel {
  const TitleApiModel({
    required this.id,
    required this.title,
    required this.type,
    required this.poster,
    required this.access,
    this.synopsis = '',
    this.backdrop = '',
    this.description = '',
    this.language = '',
    this.releaseYear,
    this.releaseAt,
    this.ageRating,
    this.advisories = const [],
    this.categoryIds = const [],
    this.cast = const [],
    this.crew = const [],
    this.format,
    this.video,
    this.trailer,
    this.captions = const [],
    this.seasons = const [],
    this.ratings,
    this.views = 0,
    this.featured = false,
  });

  final String id;
  final String title;
  final String type;
  final String synopsis;
  final String description;
  final String poster;
  final String backdrop;
  final String language;
  final int? releaseYear;
  final DateTime? releaseAt;
  final String? ageRating;
  final List<String> advisories;
  final List<String> categoryIds;
  final List<CreditApiModel> cast;
  final List<CreditApiModel> crew;

  /// `series` for a series, absent for a film.
  final String? format;
  final VideoApiModel? video;
  final TrailerApiModel? trailer;
  final List<CaptionApiModel> captions;
  final List<SeasonApiModel> seasons;
  final RatingsApiModel? ratings;
  final int views;
  final bool featured;
  final AccessApiModel access;

  factory TitleApiModel.fromJson(Map<String, dynamic> json) => _$TitleApiModelFromJson(json);

  Film toEntity() => Film(
        id: id,
        title: title,
        type: type,
        synopsis: synopsis,
        description: description,
        poster: poster,
        backdrop: backdrop,
        language: language,
        releaseYear: releaseYear,
        releaseAt: releaseAt,
        ageRating: ageRating,
        advisories: advisories,
        categoryIds: categoryIds,
        cast: [for (final c in cast) c.toEntity()],
        crew: [for (final c in crew) c.toEntity()],
        durationSeconds: format == 'series' ? 0 : (video?.duration ?? 0),
        trailerUrl: trailer?.readyUrl,
        captions: [for (final c in captions) c.toEntity()],
        seasons: format == 'series' ? [for (final s in seasons) s.toEntity()] : const [],
        ratings: ratings?.toEntity(),
        views: views,
        featured: featured,
        isSeries: format == 'series',
        access: access.toTier(),
      );
}

// ── Access ──

@JsonSerializable(createToJson: false)
class AccessApiModel {
  const AccessApiModel({required this.tier});

  /// `free`, `subscription` or `ppv` on the wire.
  final String tier;

  factory AccessApiModel.fromJson(Map<String, dynamic> json) => _$AccessApiModelFromJson(json);

  /// An unknown tier locks the title rather than opening it.
  AccessTier toTier() => switch (tier) {
        'free' => AccessTier.free,
        'ppv' => AccessTier.payPerView,
        _ => AccessTier.subscription,
      };
}

// ── Media ──

@JsonSerializable(createToJson: false)
class VideoApiModel {
  const VideoApiModel({this.status = 'none', this.duration = 0});

  /// `none`, `processing`, `ready` or `failed`.
  final String status;
  final int duration;

  factory VideoApiModel.fromJson(Map<String, dynamic> json) => _$VideoApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class TrailerApiModel {
  const TrailerApiModel({this.status = 'none', this.playbackUrl});
  final String status;
  final String? playbackUrl;

  factory TrailerApiModel.fromJson(Map<String, dynamic> json) => _$TrailerApiModelFromJson(json);

  /// The trailer's stream once it's ready; trailers are public previews.
  String? get readyUrl => status == 'ready' && (playbackUrl ?? '').isNotEmpty ? playbackUrl : null;
}

@JsonSerializable(createToJson: false)
class CaptionApiModel {
  const CaptionApiModel({required this.lang, required this.label, required this.src});
  final String lang;
  final String label;
  final String src;

  factory CaptionApiModel.fromJson(Map<String, dynamic> json) => _$CaptionApiModelFromJson(json);
  Caption toEntity() => Caption(lang: lang, label: label, src: src);
}

// ── People and ratings ──

@JsonSerializable(createToJson: false)
class CreditApiModel {
  const CreditApiModel({required this.name, this.role = ''});
  final String name;
  final String role;

  factory CreditApiModel.fromJson(Map<String, dynamic> json) => _$CreditApiModelFromJson(json);
  Credit toEntity() => Credit(name: name, role: role);
}

@JsonSerializable(createToJson: false)
class RatingsApiModel {
  const RatingsApiModel({this.love = 0, this.like = 0, this.meh = 0});
  final int love;
  final int like;
  final int meh;

  factory RatingsApiModel.fromJson(Map<String, dynamic> json) => _$RatingsApiModelFromJson(json);
  Ratings toEntity() => Ratings(love: love, like: like, meh: meh);
}

// ── Series ──

@JsonSerializable(createToJson: false)
class SeasonApiModel {
  const SeasonApiModel({required this.number, this.title = '', this.episodes = const []});
  final int number;
  final String title;
  final List<EpisodeApiModel> episodes;

  factory SeasonApiModel.fromJson(Map<String, dynamic> json) => _$SeasonApiModelFromJson(json);
  Season toEntity() => Season(number: number, title: title, episodes: [for (final e in episodes) e.toEntity(number)]);
}

@JsonSerializable(createToJson: false)
class EpisodeApiModel {
  const EpisodeApiModel({
    required this.id,
    required this.number,
    this.title = '',
    this.synopsis = '',
    this.still = '',
    this.video,
    this.intro,
    this.releaseAt,
  });

  final String id;
  final int number;
  final String title;
  final String synopsis;
  final String still;
  final VideoApiModel? video;
  final IntroApiModel? intro;
  final DateTime? releaseAt;

  factory EpisodeApiModel.fromJson(Map<String, dynamic> json) => _$EpisodeApiModelFromJson(json);

  Episode toEntity(int season) => Episode(
        id: id,
        number: number,
        seasonNumber: season,
        title: title,
        synopsis: synopsis,
        still: still,
        durationSeconds: video?.duration ?? 0,
        ready: video?.status == 'ready',
        releaseAt: releaseAt,
        intro: intro?.toEntity(),
      );
}

@JsonSerializable(createToJson: false)
class IntroApiModel {
  const IntroApiModel({required this.start, required this.end});
  final double start;
  final double end;

  factory IntroApiModel.fromJson(Map<String, dynamic> json) => _$IntroApiModelFromJson(json);

  /// An intro that ends before it starts is ignored.
  Intro? toEntity() => end > start ? Intro(start: start, end: end) : null;
}

// ── Taxonomy ──

/// A type or a category from `GET streaming/types` / `streaming/categories`.
@JsonSerializable(createToJson: false)
class TagApiModel {
  const TagApiModel({required this.id, required this.name});
  final String id;
  final String name;

  factory TagApiModel.fromJson(Map<String, dynamic> json) => _$TagApiModelFromJson(json);
  Tag toEntity() => Tag(id: id, name: name);
}
