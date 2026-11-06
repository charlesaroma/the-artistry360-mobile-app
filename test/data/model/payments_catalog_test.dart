import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/model/legal_api_model.dart';
import 'package:artistry360_stream/data/model/payments_catalog_api_model.dart';
import 'package:artistry360_stream/domain/models/film_pricing.dart';
import 'package:artistry360_stream/domain/models/legal_doc.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';
import 'package:artistry360_stream/utils/money.dart';

dynamic demo(String name) => jsonDecode(File('assets/demo/$name.json').readAsStringSync());

void main() {
  final api = CatalogApiModel.fromJson(demo('payments_catalog') as Map<String, dynamic>);

  test('the store price wins; the Studio price is the fallback', () {
    final apple = api.toEntity(apple: true, price: (id, ugx) => id.endsWith('plan.monthly') ? r'$4.99' : formatUGX(ugx));
    expect(apple.plans.firstWhere((p) => p.id == 'plan_monthly').priceLabel, r'$4.99');
    expect(apple.plans.firstWhere((p) => p.id == 'plan_quarterly').priceLabel, 'UGX 55,000');
    expect(apple.plans.map((p) => p.interval), [PlanInterval.week, PlanInterval.month, PlanInterval.quarter, PlanInterval.year]);
    expect(apple.plans.where((p) => p.highlight).single.name, 'Monthly');
  });

  test('each platform gets its own product ids; films rent for 24 hours and follow the premiere', () {
    expect(api.productIds(apple: true), everyElement(startsWith('com.theartistry360.stream.')));
    expect(api.productIds(apple: false), contains('plan_monthly'));
    final c = api.toEntity(apple: false, price: (_, ugx) => formatUGX(ugx));
    expect(c.rentalHours, 24);
    expect(c.films.keys, containsAll(['ttl_004', 'ttl_012', 'ttl_013']));
    // One shared product per price, not one per film.
    expect(api.productIds(apple: false), containsAll(['film_100000', 'film_50000', 'film_1000']));
    final early = c.films['ttl_004']!.quoteAt(DateTime.utc(2026, 11, 6));
    expect((early.stage, early.priceLabel), (FilmStage.early, 'UGX 100,000'));
    expect(c.films['ttl_012']!.quoteAt(DateTime.utc(2026, 11, 6)).priceLabel, 'UGX 50,000');
    expect(c.films['ttl_013']!.quoteAt(DateTime.utc(2026, 11, 6)).priceLabel, 'UGX 1,000');
  });

  test('every legal page parses: paragraphs, lists and tables', () {
    for (final entry in demo('legal/index') as List) {
      final slug = (entry as Map)['slug'] as String;
      final doc = legalDocFromJson(demo('legal/$slug') as Map<String, dynamic>);
      expect(doc.sections, isNotEmpty, reason: slug);
    }
    final privacy = legalDocFromJson(demo('legal/privacy') as Map<String, dynamic>);
    final blocks = privacy.sections.expand((s) => s.blocks);
    expect(blocks.whereType<LegalTable>(), isNotEmpty);
    expect(blocks.whereType<LegalList>(), isNotEmpty);
  });

  test('UGX formatting', () {
    expect(formatUGX(20000), 'UGX 20,000');
    expect(formatUGX(1500000), 'UGX 1,500,000');
    expect(formatUGX(500), 'UGX 500');
  });
}
