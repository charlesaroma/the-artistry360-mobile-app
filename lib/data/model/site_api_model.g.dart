// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SiteApiModel _$SiteApiModelFromJson(Map<String, dynamic> json) => SiteApiModel(
  hero: json['hero'] == null
      ? const HeroApiModel()
      : HeroApiModel.fromJson(json['hero'] as Map<String, dynamic>),
  rows:
      (json['rows'] as List<dynamic>?)
          ?.map((e) => RowApiModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  community: json['community'] == null
      ? const CommunityApiModel()
      : CommunityApiModel.fromJson(json['community'] as Map<String, dynamic>),
);

HeroApiModel _$HeroApiModelFromJson(Map<String, dynamic> json) => HeroApiModel(
  featuredIds:
      (json['featuredIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

RowApiModel _$RowApiModelFromJson(Map<String, dynamic> json) => RowApiModel(
  id: json['id'] as String,
  label: json['label'] as String,
  source: json['source'] as String,
  enabled: json['enabled'] as bool? ?? true,
);

CommunityApiModel _$CommunityApiModelFromJson(Map<String, dynamic> json) =>
    CommunityApiModel(
      enabled: json['enabled'] as bool? ?? false,
      heading: json['heading'] as String? ?? '',
      body: json['body'] as String? ?? '',
      channelUrl: json['channelUrl'] as String?,
      groupUrl: json['groupUrl'] as String?,
    );
