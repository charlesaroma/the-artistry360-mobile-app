// ─── Payments Catalog API Model ───────────────────────────────────
// `GET payments/catalog` (assets/demo/payments_catalog.json): what the Studio
// sells, and the App Store and Google Play product behind each item.
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/film_pricing.dart';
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
        for (final f in films.offers) ...f.stores.map((s) => s.idFor(apple: apple)),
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
              interval: PlanInterval.fromApi(p.interval, name: p.period?.name, days: p.period?.days),
              priceLabel: price(p.store.idFor(apple: apple), p.priceUGX),
              benefits: p.benefits,
              highlight: p.highlight,
            ),
        ],
        films: {for (final f in films.offers) f.titleId: f.toEntity(apple: apple, price: price)},
      );
}

@JsonSerializable(createToJson: false)
class PlanApiModel {
  const PlanApiModel({required this.id, required this.name, required this.priceUGX, required this.interval, required this.store, this.period, this.benefits = const [], this.highlight = false});
  final String id;
  final String name;
  final int priceUGX;
  final String interval;
  final List<String> benefits;
  final bool highlight;
  final StoreIdsApiModel store;

  /// The billing period's own name and length, when the API sends them.
  final PeriodApiModel? period;

  factory PlanApiModel.fromJson(Map<String, dynamic> json) => _$PlanApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FilmsApiModel {
  const FilmsApiModel({this.rentalHours = 24, this.offers = const []});
  final int rentalHours;
  final List<FilmOfferApiModel> offers;

  factory FilmsApiModel.fromJson(Map<String, dynamic> json) => _$FilmsApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class PeriodApiModel {
  const PeriodApiModel({required this.name, required this.days});
  final String name;
  final int days;

  factory PeriodApiModel.fromJson(Map<String, dynamic> json) => _$PeriodApiModelFromJson(json);
}

/// A film for rent. Either one price (`priceUGX` + `store`), or a premiere
/// schedule: `premiereAt`, `premiereDays` and a price + store product for each
/// of `early`, `premiere` and `standard`. The store products are shared by
/// price (film_100000, film_50000, film_1000), not made per film.
@JsonSerializable(createToJson: false)
class FilmOfferApiModel {
  const FilmOfferApiModel({required this.titleId, this.priceUGX, this.store, this.premiereAt, this.premiereDays = defaultPremiereDays, this.stages = const {}});
  final String titleId;
  final int? priceUGX;
  final StoreIdsApiModel? store;
  final DateTime? premiereAt;
  final int premiereDays;
  final Map<String, StageApiModel> stages;

  factory FilmOfferApiModel.fromJson(Map<String, dynamic> json) => _$FilmOfferApiModelFromJson(json);

  /// Every store product this film can be bought with.
  Iterable<StoreIdsApiModel> get stores => [?store, for (final s in stages.values) s.store];

  /// The price and store product for the stage at [now]; without a schedule, the single one.
  ({int priceUGX, StoreIdsApiModel store})? offerAt(DateTime now) {
    if (stages.isEmpty) return priceUGX == null || store == null ? null : (priceUGX: priceUGX!, store: store!);
    final s = stages[stageAt(premiereAt: premiereAt, premiereDays: premiereDays, now: now).name] ?? stages['standard'];
    return s == null ? null : (priceUGX: s.priceUGX, store: s.store);
  }

  FilmOffer toEntity({required bool apple, required String Function(String productId, int priceUGX) price}) {
    final standard = stages['standard'];
    final single = standard != null
        ? price(standard.store.idFor(apple: apple), standard.priceUGX)
        : (store == null ? '' : price(store!.idFor(apple: apple), priceUGX ?? 0));
    return FilmOffer(
      titleId: titleId,
      priceLabel: single,
      premiereAt: premiereAt,
      premiereDays: premiereDays,
      stagePrices: {
        for (final e in stages.entries)
          if (FilmStage.values.asNameMap()[e.key] case final stage?) stage: price(e.value.store.idFor(apple: apple), e.value.priceUGX),
      },
    );
  }
}

@JsonSerializable(createToJson: false)
class StageApiModel {
  const StageApiModel({required this.priceUGX, required this.store});
  final int priceUGX;
  final StoreIdsApiModel store;

  factory StageApiModel.fromJson(Map<String, dynamic> json) => _$StageApiModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class StoreIdsApiModel {
  const StoreIdsApiModel({required this.apple, required this.google});
  final String apple;
  final String google;

  factory StoreIdsApiModel.fromJson(Map<String, dynamic> json) => _$StoreIdsApiModelFromJson(json);

  String idFor({required bool apple}) => apple ? this.apple : google;
}
