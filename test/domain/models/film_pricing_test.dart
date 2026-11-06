import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/models/film_pricing.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';

void main() {
  final premiere = DateTime.utc(2026, 12, 12, 18);
  FilmStage at(DateTime now, {int days = 14}) => stageAt(premiereAt: premiere, premiereDays: days, now: now);

  test('early access, premiere and standard, at every boundary', () {
    expect(at(premiere.subtract(const Duration(milliseconds: 1))), FilmStage.early);
    expect(at(premiere), FilmStage.premiere);
    expect(at(premiere.add(const Duration(days: 14)).subtract(const Duration(milliseconds: 1))), FilmStage.premiere);
    expect(at(premiere.add(const Duration(days: 14))), FilmStage.standard);
    expect(at(premiere.add(const Duration(days: 400))), FilmStage.standard);
  });

  test('no premiere date means standard, and nothing changes later', () {
    expect(stageAt(premiereAt: null, now: DateTime.utc(2030)), FilmStage.standard);
    expect(nextChangeAt(premiereAt: null, now: DateTime.utc(2030)), isNull);
  });

  test('the next change is the premiere, then the end of the premiere price, then none', () {
    expect(nextChangeAt(premiereAt: premiere, now: premiere.subtract(const Duration(days: 3))), premiere);
    expect(nextChangeAt(premiereAt: premiere, now: premiere.add(const Duration(days: 1))), premiere.add(const Duration(days: 14)));
    expect(nextChangeAt(premiereAt: premiere, now: premiere.add(const Duration(days: 30))), isNull);
  });

  test('an offer quotes the price of the current stage', () {
    final offer = FilmOffer(
      titleId: 't',
      priceLabel: 'UGX 1,000',
      premiereAt: premiere,
      stagePrices: const {FilmStage.early: 'UGX 100,000', FilmStage.premiere: 'UGX 50,000', FilmStage.standard: 'UGX 1,000'},
    );
    expect(offer.quoteAt(premiere.subtract(const Duration(days: 1))).priceLabel, 'UGX 100,000');
    expect(offer.quoteAt(premiere).priceLabel, 'UGX 50,000');
    expect(offer.quoteAt(premiere.add(const Duration(days: 20))).priceLabel, 'UGX 1,000');
    expect(const FilmOffer(titleId: 't', priceLabel: 'UGX 8,000').quoteAt(DateTime.utc(2027)).priceLabel, 'UGX 8,000');
  });

  test('a billing period the app does not know is built from the API', () {
    expect(PlanInterval.fromApi('week').days, 7);
    final custom = PlanInterval.fromApi('fortnight', name: 'Fortnightly', days: 14);
    expect((custom.per, custom.days), ('fortnightly', 14));
    expect(PlanInterval.fromApi('month', name: 'Monthly', days: 30), PlanInterval.month);
  });
}
