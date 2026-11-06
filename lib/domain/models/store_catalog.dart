// ─── Store Catalog ────────────────────────────────────────────────
// What can be bought, as the Studio sets it (GET payments/catalog). Pure Dart.

import 'package:artistry360_stream/domain/models/film_pricing.dart';

/// How often a plan bills. The Studio edits these (a weekly plan, say), so
/// this is data, not a fixed list: [days] is what one payment lasts.
class PlanInterval {
  const PlanInterval({required this.per, required this.adverb, required this.days});

  /// "UGX 20,000 / month".
  final String per;

  /// "Billed monthly".
  final String adverb;
  final int days;

  static const week = PlanInterval(per: 'week', adverb: 'weekly', days: 7);
  static const month = PlanInterval(per: 'month', adverb: 'monthly', days: 30);
  static const quarter = PlanInterval(per: '3 months', adverb: 'every 3 months', days: 91);
  static const year = PlanInterval(per: 'year', adverb: 'yearly', days: 365);
  static const known = {'week': week, 'month': month, 'quarter': quarter, 'year': year};

  /// A period by id; one the app doesn't know yet is built from the API's
  /// own name and length, so a new Studio period shows correctly.
  factory PlanInterval.fromApi(String id, {String? name, int? days}) {
    final k = known[id];
    if (name == null || days == null) return k ?? month;
    if (k != null && k.days == days) return k;
    return PlanInterval(per: name.toLowerCase(), adverb: name.toLowerCase(), days: days);
  }
}

class Plan {
  const Plan({required this.id, required this.name, required this.interval, required this.priceLabel, this.benefits = const [], this.highlight = false});
  final String id;
  final String name;
  final PlanInterval interval;

  /// The price as the store will charge it ("UGX 20,000", or the App
  /// Store's local price). Always the store's figure when it has one.
  final String priceLabel;
  final List<String> benefits;

  /// The Studio's pick: shown as "Most popular".
  final bool highlight;
}

/// A film for rent: watch for [StoreCatalog.rentalHours] from payment.
class FilmOffer {
  const FilmOffer({required this.titleId, required this.priceLabel, this.stagePrices = const {}, this.premiereAt, this.premiereDays = defaultPremiereDays});
  final String titleId;

  /// The price when the film has no premiere schedule (and the standard one otherwise).
  final String priceLabel;

  /// Each stage's price as the store will charge it; empty without a schedule.
  final Map<FilmStage, String> stagePrices;
  final DateTime? premiereAt;
  final int premiereDays;

  /// The stage, its price and when it changes, at [now].
  FilmQuote quoteAt(DateTime now) {
    final stage = stageAt(premiereAt: premiereAt, premiereDays: premiereDays, now: now);
    return FilmQuote(stage, stagePrices[stage] ?? priceLabel, nextChangeAt(premiereAt: premiereAt, premiereDays: premiereDays, now: now));
  }
}

class FilmQuote {
  const FilmQuote(this.stage, this.priceLabel, this.changesAt);
  final FilmStage stage;
  final String priceLabel;
  final DateTime? changesAt;
}

class StoreCatalog {
  const StoreCatalog({required this.plans, required this.films, this.rentalHours = 24});
  final List<Plan> plans;

  /// By title id.
  final Map<String, FilmOffer> films;
  final int rentalHours;

  static const empty = StoreCatalog(plans: [], films: {});
}
