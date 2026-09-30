// ─── Payments Catalog API Model ───────────────────────────────────
// `GET payments/catalog` (assets/demo/payments_catalog.json): what the Studio
// sells, and the App Store and Google Play product behind each item.
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/store_catalog.dart';

part 'payments_catalog_api_model.g.dart';

@JsonSerializable(createToJson: false)
class CatalogApiModel {
  const CatalogApiModel({this.plans = const [], this.films = const FilmsApiModel()});
  final List<PlanApiModel> plans;
  final FilmsApiModel films;

  factory CatalogApiModel.fromJson(Map<String, dynamic> json) => _$CatalogApiModelFromJson(json);

  /// Every store product id for this platform, to look up their prices.
  Set<String> productIds({required bool apple}) => {
        for (final p in plans) p.store.idFor(apple: apple),
        for (final f in films.offers) f.store.idFor(apple: apple),
      };

  /// [price] turns a product id and the Studio's UGX price into the label to
  /// show: the store's own price when it has one.
  StoreCatalog toEntity({required bool apple, required String Function(String productId, int priceUGX) price}) => StoreCatalog(
        rentalHours: films.rentalHours,
        plans: [
          for (final p in plans)
            Plan(
              id: p.id,
              name: p.name,
              interval: PlanInterval.values.asNameMap()[p.interval] ?? PlanInterval.month,
              priceLabel: price(p.store.idFor(apple: apple), p.priceUGX),
              benefits: p.benefits,
              highlight: p.highlight,
            ),
        ],
        films: {for (final f in films.offers) f.titleId: FilmOffer(titleId: f.titleId, priceLabel: price(f.store.idFor(apple: apple), f.priceUGX))},
      );
}

@JsonSerializable(createToJson: false)
class PlanApiModel {
  const PlanApiModel({required this.id, required this.name, required this.priceUGX, required this.interval, required this.store, this.benefits = const [], this.highlight = false});
  final String id;
  final String name;
  final int priceUGX;
  final String interval;
  final List<String> benefits;
  final bool highlight;
  final StoreIdsApiModel store;

  factory PlanApiModel.fromJson(Map<String, dynamic> json) => _$PlanApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FilmsApiModel {
  const FilmsApiModel({this.rentalHours = 48, this.offers = const []});
  final int rentalHours;
  final List<FilmOfferApiModel> offers;

  factory FilmsApiModel.fromJson(Map<String, dynamic> json) => _$FilmsApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FilmOfferApiModel {
  const FilmOfferApiModel({required this.titleId, required this.priceUGX, required this.store});
  final String titleId;
  final int priceUGX;
  final StoreIdsApiModel store;

  factory FilmOfferApiModel.fromJson(Map<String, dynamic> json) => _$FilmOfferApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class StoreIdsApiModel {
  const StoreIdsApiModel({required this.apple, required this.google});
  final String apple;
  final String google;

  factory StoreIdsApiModel.fromJson(Map<String, dynamic> json) => _$StoreIdsApiModelFromJson(json);

  String idFor({required bool apple}) => apple ? this.apple : google;
}
