// ─── Screen Tour ──────────────────────────────────────────────────
// Opens every screen as a signed-in demo member, on three phones, and fails
// on any layout overflow or framework error. The player is left out: its
// video needs a real device (checked on the simulator instead).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/app.dart';
import 'package:artistry360_stream/config/environment.dart';
import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/routing/router.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';

const screens = [
  Routes.home,
  Routes.films,
  '/films?tab=series&genre=cat_drama&access=free',
  Routes.search,
  Routes.myList,
  '/title/ttl_001', // a film in the plan
  '/title/ttl_020', // a series, with episodes
  '/title/ttl_012', // a rental not bought: the paywall button
  Routes.plans,
  Routes.account,
  Routes.membership,
  Routes.profile,
  Routes.devices,
  Routes.playback,
  Routes.notifications,
  Routes.activity,
  Routes.privacy,
  Routes.help,
  Routes.legalList,
  Routes.about,
  '/legal/privacy', // tables and lists
  '/legal/terms',
];

/// Phone and tablet sizes in physical pixels, with their pixel ratio and text scale.
const phones = {
  'iPhone 16 (390 × 844)': (Size(1170, 2532), 3.0, 1.0),
  'iPhone SE (320 × 568)': (Size(640, 1136), 2.0, 1.0),
  'text at 200%': (Size(1170, 2532), 3.0, 2.0),
  'iPad 11" portrait (834 × 1194)': (Size(1668, 2388), 2.0, 1.0),
  'iPad 11" landscape (1194 × 834)': (Size(2388, 1668), 2.0, 1.0),
  'iPad 13" portrait (1032 × 1376)': (Size(2064, 2752), 2.0, 1.0),
};

final member = Member(
  id: 'm_tour',
  name: 'Nakato Grace',
  email: 'nakato@example.com',
  phone: '+256772123456',
  methods: const {SignInMethod.password, SignInMethod.google},
  subscription: Subscription(planId: 'plan_monthly', status: 'active', renewsAt: DateTime(2099, 10, 23)),
  purchases: const ['ttl_004'],
);

/// The last error Flutter reported in full (which widget, which file).
String? lastReport;

/// Fails with that full report, not just the error's message.
void expectClean(WidgetTester tester, String where) {
  final e = tester.takeException();
  if (e == null) return;
  fail('$where\n${lastReport ?? e}');
}

void main() {
  for (final MapEntry(key: phone, value: (size, ratio, textScale)) in phones.entries) {
    testWidgets('every screen fits: $phone', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      // A signed-in demo member, as if they'd opened the app before.
      FlutterSecureStorage.setMockInitialValues({'a360.demo_member': jsonEncode(MemberApiModel.fromEntity(member).toJson())});
      SharedPreferences.setMockInitialValues({});

      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump(const Duration(milliseconds: 250));
        }
        await tester.pumpAndSettle();
      }

      final report = FlutterError.onError;
      FlutterError.onError = (details) {
        lastReport = details.toString();
        report?.call(details);
      };
      addTearDown(() => FlutterError.onError = report);

      await tester.pumpWidget(ProviderScope(
        overrides: [flavorProvider.overrideWithValue(Flavor.development), networkImagesProvider.overrideWithValue(false)],
        child: const Artistry360App(),
      ));
      await settle();
      final router = ProviderScope.containerOf(tester.element(find.byType(Artistry360App))).read(routerProvider);

      for (final route in screens) {
        router.go(route);
        await settle();
        expectClean(tester, '$route on $phone');
        // Scroll to the end, so everything below the fold is built and laid out too.
        final scrollables = find.byType(Scrollable);
        if (scrollables.evaluate().isNotEmpty) {
          await tester.drag(scrollables.first, const Offset(0, -6000), warnIfMissed: false);
          await settle();
          expectClean(tester, '$route (scrolled) on $phone');
        }
      }
      router.go(Routes.account); // leave on a quiet screen
      await settle();
    });
  }
}
