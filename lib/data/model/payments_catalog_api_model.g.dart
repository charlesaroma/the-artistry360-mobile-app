// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payments_catalog_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogApiModel _$CatalogApiModelFromJson(Map<String, dynamic> json) =>
    CatalogApiModel(
      plans:
          (json['plans'] as List<dynamic>?)
              ?.map((e) => PlanApiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      films: json['films'] == null
          ? const FilmsApiModel()
          : FilmsApiModel.fromJson(json['films'] as Map<String, dynamic>),
    );

PlanApiModel _$PlanApiModelFromJson(Map<String, dynamic> json) => PlanApiModel(
  id: json['id'] as String,
  name: json['name'] as String,
  priceUGX: (json['priceUGX'] as num).toInt(),
  interval: json['interval'] as String,
  store: StoreIdsApiModel.fromJson(json['store'] as Map<String, dynamic>),
  period: json['period'] == null
      ? null
      : PeriodApiModel.fromJson(json['period'] as Map<String, dynamic>),
  benefits:
      (json['benefits'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  highlight: json['highlight'] as bool? ?? false,
);

FilmsApiModel _$FilmsApiModelFromJson(Map<String, dynamic> json) =>
    FilmsApiModel(
      rentalHours: (json['rentalHours'] as num?)?.toInt() ?? 24,
      offers:
          (json['offers'] as List<dynamic>?)
              ?.map(
                (e) => FilmOfferApiModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

PeriodApiModel _$PeriodApiModelFromJson(Map<String, dynamic> json) =>
    PeriodApiModel(
      name: json['name'] as String,
      days: (json['days'] as num).toInt(),
    );

FilmOfferApiModel _$FilmOfferApiModelFromJson(Map<String, dynamic> json) =>
    FilmOfferApiModel(
      titleId: json['titleId'] as String,
      priceUGX: (json['priceUGX'] as num?)?.toInt(),
      store: json['store'] == null
          ? null
          : StoreIdsApiModel.fromJson(json['store'] as Map<String, dynamic>),
      premiereAt: json['premiereAt'] == null
          ? null
          : DateTime.parse(json['premiereAt'] as String),
      premiereDays:
          (json['premiereDays'] as num?)?.toInt() ?? defaultPremiereDays,
      stages:
          (json['stages'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, StageApiModel.fromJson(e as Map<String, dynamic>)),
          ) ??
          const {},
    );

StageApiModel _$StageApiModelFromJson(Map<String, dynamic> json) =>
    StageApiModel(
      priceUGX: (json['priceUGX'] as num).toInt(),
      store: StoreIdsApiModel.fromJson(json['store'] as Map<String, dynamic>),
    );

StoreIdsApiModel _$StoreIdsApiModelFromJson(Map<String, dynamic> json) =>
    StoreIdsApiModel(
      apple: json['apple'] as String,
      google: json['google'] as String,
    );
