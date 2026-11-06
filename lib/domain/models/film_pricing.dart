// ─── Film Pricing ─────────────────────────────────────────────────
// A pay-per-view film's price follows its premiere: early access before it,
// premiere pricing for a while after it, then the standard price. The same
// rule as the websites (utils/streaming.js, utils/access.js). Display only:
// the server prices the purchase when it verifies the store's receipt.
// Pure Dart.

enum FilmStage {
  early('Early access'),
  premiere('Premiere price'),
  standard('');

  const FilmStage(this.label);

  /// Shown beside the price; empty for the standard stage.
  final String label;
}

/// How long the premiere price lasts when the API doesn't say.
const defaultPremiereDays = 14;

/// The stage at [now]. With no premiere date a film is simply standard.
FilmStage stageAt({required DateTime? premiereAt, int premiereDays = defaultPremiereDays, required DateTime now}) {
  if (premiereAt == null) return FilmStage.standard;
  if (now.isBefore(premiereAt)) return FilmStage.early;
  if (now.isBefore(premiereAt.add(Duration(days: premiereDays)))) return FilmStage.premiere;
  return FilmStage.standard;
}

/// When the price next changes, or null once it is standard.
DateTime? nextChangeAt({required DateTime? premiereAt, int premiereDays = defaultPremiereDays, required DateTime now}) {
  if (premiereAt == null) return null;
  return switch (stageAt(premiereAt: premiereAt, premiereDays: premiereDays, now: now)) {
    FilmStage.early => premiereAt,
    FilmStage.premiere => premiereAt.add(Duration(days: premiereDays)),
    FilmStage.standard => null,
  };
}
