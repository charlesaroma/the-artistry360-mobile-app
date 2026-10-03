// ─── Store Catalog ────────────────────────────────────────────────
// What can be bought, as the Studio sets it (GET payments/catalog). Pure Dart.

enum PlanInterval {
  month('month', 'monthly'),
  quarter('3 months', 'every 3 months'),
  year('year', 'yearly');

  const PlanInterval(this.per, this.adverb);

  /// "UGX 20,000 / month".
  final String per;

  /// "Billed monthly".
  final String adverb;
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

/// A film for rent: watch for [StoreCatalog.rentalHours] from first play.
class FilmOffer {
  const FilmOffer({required this.titleId, required this.priceLabel});
  final String titleId;
  final String priceLabel;
}

class StoreCatalog {
  const StoreCatalog({required this.plans, required this.films, this.rentalHours = 24});
  final List<Plan> plans;

  /// By title id.
  final Map<String, FilmOffer> films;
  final int rentalHours;

  static const empty = StoreCatalog(plans: [], films: {});
}
