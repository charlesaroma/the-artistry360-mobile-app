// ─── Site DTO ─────────────────────────────────────────────────────
// `GET stream/site` as the API sends it (assets/demo/site.json).
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/site_config.dart';

part 'site_api_model.g.dart';

@JsonSerializable(createToJson: false)
class SiteApiModel {
  const SiteApiModel({this.hero = const HeroApiModel(), this.rows = const [], this.community = const CommunityApiModel()});
  final HeroApiModel hero;
  final List<RowApiModel> rows;
  final CommunityApiModel community;

  factory SiteApiModel.fromJson(Map<String, dynamic> json) => _$SiteApiModelFromJson(json);

  SiteConfig toEntity() => SiteConfig(
        heroIds: hero.featuredIds,
        rows: [
          for (final r in rows)
            if (r.enabled) RowSpec(id: r.id, label: r.label, source: r.source),
        ],
        community: community.toEntity(),
      );
}

@JsonSerializable(createToJson: false)
class HeroApiModel {
  const HeroApiModel({this.featuredIds = const []});
  final List<String> featuredIds;

  factory HeroApiModel.fromJson(Map<String, dynamic> json) => _$HeroApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class RowApiModel {
  const RowApiModel({required this.id, required this.label, required this.source, this.enabled = true});
  final String id;
  final String label;
  final String source;
  final bool enabled;

  factory RowApiModel.fromJson(Map<String, dynamic> json) => _$RowApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class CommunityApiModel {
  const CommunityApiModel({this.enabled = false, this.heading = '', this.body = '', this.channelUrl, this.groupUrl});
  final bool enabled;
  final String heading;
  final String body;
  final String? channelUrl;
  final String? groupUrl;

  factory CommunityApiModel.fromJson(Map<String, dynamic> json) => _$CommunityApiModelFromJson(json);

  /// Links that aren't https WhatsApp links are dropped here.
  Community toEntity() => Community(
        enabled: enabled,
        heading: heading,
        body: body,
        channelUrl: isCommunityLink(channelUrl) ? channelUrl : null,
        groupUrl: isCommunityLink(groupUrl) ? groupUrl : null,
      );
}
